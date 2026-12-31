#!/usr/bin/env node
// Keeps each branch to its own task, and keeps the tests honest.
//   node tools/loop/lock.mjs [base] [head] [branch]     origin/main, HEAD and the current branch by default
import { appendFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { ownerOf, parse } from './tasks.mjs';
import { git, idOf, isFinished, show } from './repo.mjs';

/** Only Claude's branches may touch these. */
const SHARED = ['.github/', 'tools/', 'game/core/', 'docs/', 'AGENTS.md', 'CLAUDE.md', 'README.md', 'project.godot', 'export_presets.cfg', '.gitignore', '.gitattributes'];
/** Checks that pass whatever the game does. */
const HOLLOW = [/\bor\s+true\b/, /\|\|\s*true\b/, /\btrue\s*(or\b|\|\|)/, /\bcheck\(\s*(true|not false|1)\s*,/, /\bequal\(\s*([\w."']+)\s*,\s*\1\s*,/];

/**
 * files: [{ status: 'A' | 'M' | 'D', path, added: [new lines] }], task: from TASKS.md, or null.
 * Returns what's wrong, in words. An empty array means the branch may go in.
 */
export function problems(files, task, branch) {
  const wrong = [];
  for (const f of files) {
    if (f.path.startsWith('tests/')) for (const line of f.added ?? []) if (HOLLOW.some(h => h.test(line))) wrong.push(`${f.path} has a check that can't fail: ${line.trim().slice(0, 100)}`);
  }
  if (ownerOf(branch) === 'claude') return wrong;
  if (!task) return [...wrong, `The branch ${branch} isn't for one task on the list. Put its number in the branch's name.`];
  if (task.owner !== ownerOf(branch)) wrong.push(`${task.id} is on ${task.owner}'s list, and this branch is ${ownerOf(branch)}'s.`);
  const note = `docs/done/${task.id}.md`, tests = task.folders.map(f => f.startsWith('game/') ? f.replace('game/', 'tests/') : `tests/${f}`);
  for (const f of files) {
    if (f.path === note) continue;
    if (f.path.startsWith('tests/') && f.status !== 'A') { wrong.push(`${f.path} already exists. Tests can be added, not changed or removed.`); continue; }
    if ([...task.folders, ...tests].some(own => f.path === own || (own.endsWith('/') && f.path.startsWith(own)))) continue;
    wrong.push(SHARED.some(s => f.path.startsWith(s)) ? `${f.path} is shared. Only Claude's list changes it.` : `${f.path} is outside ${task.id}'s folder, ${task.folders.join(' and ')}.`);
  }
  return wrong;
}

/** What changed on head since it left base. A renamed file counts as one removed and one added. */
export function changes(base, head) {
  return git('diff', '--no-renames', '--name-status', `${base}...${head}`).split('\n').filter(Boolean).map(line => {
    const [status, path] = line.split('\t');
    const added = path.startsWith('tests/') && status !== 'D'
      ? git('diff', '--no-renames', '-U0', `${base}...${head}`, '--', path).split('\n').filter(l => l.startsWith('+') && !l.startsWith('+++')).map(l => l.slice(1)) : [];
    return { status: status[0], path, added };
  });
}

export function inspect(base, head, branch) {
  const id = idOf(branch, head, base), task = parse(show(base, 'docs/TASKS.md') ?? '').find(t => t.id === id) ?? null;
  const finished = ownerOf(branch) === 'claude' || (id != null && isFinished(show(head, `docs/done/${id}.md`)));
  return { id, task, finished, wrong: problems(changes(base, head), task, branch) };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [base = 'origin/main', head = 'HEAD', branch = git('rev-parse', '--abbrev-ref', 'HEAD')] = process.argv.slice(2);
  const { id, finished, wrong } = inspect(base, head, branch);
  if (process.env.GITHUB_OUTPUT) appendFileSync(process.env.GITHUB_OUTPUT, `finished=${finished}\nid=${id ?? ''}\n`);
  for (const w of wrong) console.log(`LOCKED: ${w}`);
  console.log(wrong.length ? 'LOCK FAILED' : finished ? 'LOCK PASSED' : 'LOCK PASSED so far. The task is only started.');
  process.exit(wrong.length ? 1 : 0);
}
