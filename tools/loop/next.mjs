#!/usr/bin/env node
// What to work on next.
//   node tools/loop/next.mjs grok         Grok's next task
//   node tools/loop/next.mjs chatgpt 3    ChatGPT's next three
//   node tools/loop/next.mjs --status     where everybody stands
//   node tools/loop/next.mjs --audit      is the task list itself sound?
import { readFileSync } from 'node:fs';
import { OWNERS, audit, next, parse, summary } from './tasks.mjs';
import { addResults, read, show } from './repo.mjs';

const [who, many] = process.argv.slice(2);
const file = path => { try { return readFileSync(new URL(`../../${path}`, import.meta.url), 'utf8'); } catch { return null; } };

if (who === '--audit') {
  const gdd = file('docs/GDD.md'), headings = gdd && [...gdd.matchAll(/^#{2,3} (.+)$/gm)].map(m => m[1].trim());
  const tasks = parse(file('docs/TASKS.md')), wrong = audit(tasks, headings);
  for (const w of wrong) console.log(w);
  console.log(wrong.length ? `The task list has ${wrong.length} problem${wrong.length > 1 ? 's' : ''}.` : `The task list is sound: ${tasks.length} entries.`);
  process.exit(wrong.length ? 1 : 0);
}

const state = read();
const tasks = parse(show('origin/main', 'docs/TASKS.md') ?? file('docs/TASKS.md'));
const pace = JSON.parse(show('origin/main', 'docs/PACE.json') ?? file('docs/PACE.json'));

if (who === '--status') {
  for (const s of summary(tasks, state)) console.log(`${s.owner.padEnd(8)} ${s.done}/${s.total} done, ${s.going} under way, ${s.ready} ready, ${s.waiting} waiting. Pace: ${pace[s.owner]} a day.`);
  const asks = tasks.filter(t => t.owner === 'james' && !state.done.has(t.id) && t.needs.every(n => state.done.has(n)));
  if (asks.length) console.log(`Ready for James: ${asks.map(t => `${t.id} ${t.title}`).join('; ')}`);
} else if (OWNERS.includes(who)) {
  // Grok and ChatGPT start by themselves, so they need a limit for the day. Claude is started by hand.
  state.pace = who === 'claude' ? null : pace[who];
  const trouble = state.offline ? 'GitHub can\'t be reached from here, so this may be out of date, and somebody else may have the task.' : await addResults(state, who);
  if (trouble) console.log(`Note: ${trouble}\n`);
  for (const job of next(tasks, state, who, Math.max(1, Number(many) || 1))) {
    if (job.kind === 'NOTHING') { console.log(`NOTHING TO DO. ${job.why}`); continue; }
    console.log(`${job.kind} ${job.task.id} on the branch ${job.branch}${job.why ? `\n${job.why}` : ''}\n\n${job.task.text}\n`);
  }
} else {
  console.error(`Say who you are: ${OWNERS.join(', ')}. Or use --status or --audit.`);
  process.exit(2);
}
