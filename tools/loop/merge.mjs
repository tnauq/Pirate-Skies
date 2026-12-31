#!/usr/bin/env node
// Puts finished work into main without anybody having to press a button. GitHub runs this by itself.
//   node tools/loop/merge.mjs          merge what's ready
//   node tools/loop/merge.mjs --dry    only say what would happen
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { ownerOf } from './tasks.mjs';
import { counts, git, read, slug } from './repo.mjs';
import { inspect } from './lock.mjs';

/** Time for a review to arrive after the checks pass. */
export const REVIEW_MINUTES = 30;
const OURS = ['grok', 'chatgpt', 'claude'];

/**
 * f: { branch, finished, wrong: [], check: { state: 'success' | 'failure' | 'running' | 'none', at: Date }, at: Date of the last commit,
 *      pr: null or { draft, labels: [], fork, conflicts, comments: [{ created_at, ... }] }, mainRed, now }
 */
export function decide(f) {
  const owner = ownerOf(f.branch), wait = why => ({ merge: false, why });
  if (!OURS.includes(owner)) return wait('Not one of the loop\'s branches.');
  if (f.pr?.fork) return wait('It comes from somebody else\'s copy of the repository.');
  if (owner !== 'grok' && !f.pr) return wait('No pull request yet.');
  if (!f.finished) return wait('Still being worked on.');
  if (f.pr?.draft) return wait('The pull request is a draft.');
  if (f.pr?.labels.includes('hold')) return wait('It has the "hold" label.');
  if (f.wrong.length) return wait(`Locked: ${f.wrong[0]}`);
  if (f.check.state !== 'success') return wait({ failure: 'The check failed.', running: 'The check is still running.', none: 'It hasn\'t been checked.' }[f.check.state]);
  if (f.mainRed && owner !== 'claude') return wait('main is broken. Only a fix from Claude goes in until it isn\'t.');
  if (f.pr?.conflicts) return wait('It clashes with main. Merge main into it first.');
  const open = (f.pr?.comments ?? []).filter(c => counts(c) && new Date(c.created_at) > f.at);
  if (open.length) return wait(`${open.length} review comment${open.length > 1 ? 's' : ''} came after the last change.`);
  const minutes = (f.now - f.check.at) / 6e4;
  if (f.pr && minutes < REVIEW_MINUTES) return wait(`Giving the review ${Math.ceil(REVIEW_MINUTES - minutes)} more minutes.`);
  return { merge: true, why: 'Checked, reviewed and ready.' };
}

/** GitHub treats Pirate-Skies and pirate-skies as the same place. */
const same = (a, b) => a?.toLowerCase() === b?.toLowerCase();

const api = (...args) => JSON.parse(execFileSync('gh', ['api', ...args], { encoding: 'utf8', maxBuffer: 1 << 28 }) || 'null');

function gather(b, repo, pulls, mainRed) {
  const { finished, wrong, task } = inspect('origin/main', `origin/${b.name}`, b.name);
  const run = (api(`repos/${repo}/commits/${b.sha}/check-runs`).check_runs ?? []).filter(r => r.name === 'check').sort((x, y) => new Date(y.started_at) - new Date(x.started_at))[0];
  const check = !run ? { state: 'none', at: b.at } : { state: run.status !== 'completed' ? 'running' : run.conclusion === 'success' ? 'success' : 'failure', at: new Date(run.completed_at ?? run.started_at) };
  const found = pulls.find(p => p.head.ref === b.name && same(p.head.repo?.full_name, repo));
  const full = found && api(`repos/${repo}/pulls/${found.number}`);
  const pr = full ? { number: full.number, title: full.title, draft: full.draft, labels: full.labels.map(l => l.name), fork: false, conflicts: full.mergeable === false, comments: api(`repos/${repo}/pulls/${full.number}/comments?per_page=100`) } : null;
  return { branch: b.name, sha: b.sha, at: b.at, finished, wrong, task, check, pr, mainRed, now: new Date() };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const dry = process.argv.includes('--dry'), repo = process.env.GITHUB_REPOSITORY ?? slug();
  const state = read(), pulls = api(`repos/${repo}/pulls?state=open&per_page=100`);
  const names = new Set(state.branches.filter(b => !state.done.has(b.id) || b.name.startsWith('claude/')).map(b => b.name));
  // Claude's branches don't carry a task number, so take those from the pull requests.
  const extra = pulls.filter(p => same(p.head.repo?.full_name, repo) && p.head.ref.startsWith('claude/') && !names.has(p.head.ref))
    .map(p => ({ name: p.head.ref, sha: p.head.sha, at: new Date(git('log', '-1', '--format=%cI', `origin/${p.head.ref}`)) }));
  const main = (api(`repos/${repo}/commits/main/check-runs`).check_runs ?? []).filter(r => r.name === 'main-check' && r.status === 'completed')
    .sort((x, y) => new Date(y.completed_at) - new Date(x.completed_at))[0];
  const mainRed = main?.conclusion === 'failure';
  const tidy = name => { try { execFileSync('gh', ['api', '-X', 'DELETE', `repos/${repo}/git/refs/heads/${name}`], { stdio: 'ignore' }); return true; } catch { return false; } };
  for (const b of state.dropped) console.log(`${b.name}: Dropped${dry ? '' : tidy(b.name) ? ', and tidied away' : ', but it couldn\'t be tidied away'}.`);
  let merged = 0;
  for (const b of [...state.branches.filter(x => names.has(x.name)), ...extra]) {
    let line;
    try {
      const f = gather(b, repo, pulls, mainRed), d = decide(f);
      line = d.why;
      if (d.merge && !dry) {
        const title = f.pr?.title ?? `${f.task.id}: ${f.task.title}`;
        // Naming the commit means nothing that arrived after the check can slip in.
        if (f.pr) api('-X', 'PUT', `repos/${repo}/pulls/${f.pr.number}/merge`, '-f', 'merge_method=squash', '-f', `commit_title=${title} (#${f.pr.number})`, '-f', `sha=${f.sha}`);
        else api('-X', 'POST', `repos/${repo}/merges`, '-f', 'base=main', '-f', `head=${f.sha}`, '-f', `commit_message=${title}`);
        tidy(b.name);
        merged++; line = 'Merged.';
      }
    } catch (e) { line = `Couldn't merge: ${String(e.stderr || e.message).trim().split('\n')[0]}`; }
    console.log(`${b.name}: ${line}`);
  }
  console.log(`${merged} merged.`);
  // A merge made by GitHub's own token doesn't start other workflows, so start the new build here.
  if (merged) execFileSync('gh', ['workflow', 'run', 'publish.yml', '--repo', repo, '--ref', 'main'], { stdio: 'inherit' });
}
