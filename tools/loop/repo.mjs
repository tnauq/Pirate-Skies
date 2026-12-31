// What git and GitHub know about the loop right now.
import { execFileSync } from 'node:child_process';
import { idIn, ownerOf } from './tasks.mjs';

export const git = (...args) => execFileSync('git', args, { encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'pipe'] }).trimEnd();
const quiet = (...args) => { try { return git(...args); } catch { return ''; } };
export const show = (ref, path) => { try { return git('show', `${ref}:${path}`); } catch { return null; } };

const day = date => new Intl.DateTimeFormat('en-CA', { timeZone: 'America/Chicago' }).format(date);
/** What a task's note says about it: 'started', 'stuck', 'dropped' or 'finished'. Null if there's no note. */
export const stage = note => note == null || note.trim() === '' ? null : note.trim().match(/^(STARTED|STUCK|DROPPED)\b/)?.[1].toLowerCase() ?? 'finished';
export const isFinished = note => stage(note) === 'finished';

/** owner/name of the repository on GitHub, or null. */
export const slug = () => quiet('remote', 'get-url', 'origin').match(/github\.com[/:]([^/]+\/[^/]+?)(?:\.git)?$/)?.[1] ?? null;

/** The task a branch is for: from its name, or else from the one note it adds. */
export function idOf(branch, ref = `origin/${branch}`, base = 'origin/main') {
  const named = idIn(branch);
  if (named || branch.startsWith('claude/')) return named;
  const notes = quiet('diff', '--name-only', `${base}...${ref}`, '--', 'docs/done/').split('\n').map(p => p.match(/^docs\/done\/([PD]\d+)\.md$/)?.[1]).filter(Boolean);
  return notes.length === 1 ? notes[0] : null;
}

export function read(now = new Date()) {
  // Asking for a depth would cut the history off a full copy.
  const shallow = quiet('rev-parse', '--is-shallow-repository') === 'true' ? ['--depth=200'] : [];
  let offline = false;
  try { git('fetch', '-q', '--prune', ...shallow, 'origin', '+refs/heads/*:refs/remotes/origin/*'); } catch { offline = true; }
  const main = quiet('rev-parse', '--verify', '-q', 'origin/main') ? 'origin/main' : 'HEAD';
  const doneIn = (...args) => new Set(quiet(...args).split('\n').map(p => p.match(/^docs\/done\/([PD]\d+)\.md$/)?.[1]).filter(Boolean));
  const done = doneIn('ls-tree', '--name-only', main, 'docs/done/');
  const recent = quiet('log', main, '--since=36 hours ago', '--diff-filter=A', '--name-only', '--format=@%cI', '--', 'docs/done/');
  const doneToday = new Set();
  let at = null;
  for (const line of recent.split('\n')) {
    if (line.startsWith('@')) at = new Date(line.slice(1));
    const id = line.match(/^docs\/done\/([PD]\d+)\.md$/)?.[1];
    if (id && at && day(at) === day(now)) doneToday.add(id);
  }
  const branches = quiet('for-each-ref', '--format=%(refname:lstrip=3)|%(objectname)|%(committerdate:iso-strict)', 'refs/remotes/origin').split('\n')
    .filter(l => l && !l.startsWith('main|') && !l.startsWith('HEAD|')).map(l => {
      const [name, sha, date] = l.split('|'), id = idOf(name), note = id && !done.has(id) ? show(`origin/${name}`, `docs/done/${id}.md`) : null;
      return { name, sha, id, at: new Date(date), stage: stage(note), started: note != null, finished: isFinished(note), today: day(new Date(date)) === day(now), failed: null };
    });
  const ours = branches.filter(b => b.id);
  // A dropped task is free again, so its branch doesn't count.
  return { done, doneToday, branches: ours.filter(b => b.stage !== 'dropped'), dropped: ours.filter(b => b.stage === 'dropped'), offline, now, pace: null };
}

/** Fills in `failed` for an owner's finished branches, from GitHub's public pages. Says nothing if it can't reach them. */
export async function addResults(state, owner) {
  const repo = slug();
  if (!repo) return 'This copy has no GitHub address.';
  const get = async path => {
    const r = await fetch(`https://api.github.com/repos/${repo}/${path}`, { headers: { accept: 'application/vnd.github+json' }, signal: AbortSignal.timeout(8000) });
    if (!r.ok) throw new Error(`GitHub answered ${r.status}`);
    return r.json();
  };
  try {
    for (const b of state.branches.filter(x => ownerOf(x.name) === owner && x.finished)) {
      const runs = (await get(`commits/${b.sha}/check-runs`)).check_runs ?? [];
      const bad = newest(runs, 'check');
      if (bad?.status === 'completed' && bad.conclusion !== 'success') { b.failed = `GitHub's check failed: ${bad.html_url}`; continue; }
      const [pr] = await get(`pulls?state=open&head=${repo.split('/')[0]}:${encodeURIComponent(b.name)}`);
      if (!pr) continue;
      const notes = (await get(`pulls/${pr.number}/comments?per_page=100`)).filter(c => counts(c) && new Date(c.created_at) > b.at);
      if (notes.length) b.failed = `The review left ${notes.length} comment${notes.length > 1 ? 's' : ''} on ${pr.html_url}`;
    }
    return null;
  } catch (e) { return `Couldn't ask GitHub about earlier work (${e.message}). Look at your open pull requests yourself.`; }
}

/** The latest run of a check that really ran. */
export const newest = (runs, name) => runs.filter(r => r.name === name && r.conclusion !== 'skipped').sort((x, y) => new Date(y.started_at) - new Date(x.started_at))[0] ?? null;

/** Whose review comments count: the owner's and the review bots'. Anyone can comment on a public repository. */
export const counts = c => ['OWNER', 'MEMBER', 'COLLABORATOR'].includes(c.author_association) || c.user?.type === 'Bot';
