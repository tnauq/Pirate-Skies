// Reads docs/TASKS.md and works out who does what next. No network and no git in here, so it's easy to test.

export const OWNERS = ['claude', 'chatgpt', 'grok'];
/** A branch that was started and then left alone this long can be picked up again. */
export const STALE_HOURS = 3;

/** The task number in a branch name such as grok/P07-hull, or null. */
export const idIn = name => name.match(/(?:^|[/_-])([PD]\d+)(?![0-9A-Za-z])/)?.[1] ?? null;
/** Who a branch belongs to: the part before the first slash. ChatGPT's coding tool likes to call its branches codex/. */
export const ownerOf = branch => { const first = branch.split('/')[0]; return first === 'codex' ? 'chatgpt' : first; };

export function parse(text) {
  const tasks = [];
  let task = null;
  for (const line of text.split('\n')) {
    const heading = line.match(/^### ([PD]\d+) (.+)$/);
    if (heading) {
      task = { id: heading[1], title: heading[2].trim(), owner: '', needs: [], folders: [], read: [], lines: [line] };
      tasks.push(task);
      continue;
    }
    if (/^#{1,3} /.test(line)) task = null;
    if (!task) continue;
    task.lines.push(line);
    const field = line.match(/^- \*\*(Owner|Needs|Folder|Read):\*\* (.+)$/);
    if (!field) continue;
    const value = field[2].trim();
    if (field[1] === 'Owner') task.owner = value.toLowerCase();
    if (field[1] === 'Needs') task.needs = value.match(/[PD]\d+/g) ?? [];
    if (field[1] === 'Folder') task.folders = [...value.matchAll(/`([^`]+)`/g)].map(m => m[1]);
    if (field[1] === 'Read') task.read = value.split(', ');
  }
  for (const t of tasks) t.text = t.lines.join('\n').trim();
  return tasks;
}

/** Everything wrong with the list itself. An empty array means it's sound. */
export function audit(tasks, gddHeadings = null) {
  const wrong = [], byId = new Map();
  for (const t of tasks) {
    if (byId.has(t.id)) wrong.push(`${t.id} is used twice.`);
    byId.set(t.id, t);
  }
  for (const t of tasks) {
    const question = t.id.startsWith('D');
    if (question ? t.owner !== 'james' : !OWNERS.includes(t.owner)) wrong.push(`${t.id} has no owner this loop knows: "${t.owner}".`);
    for (const n of t.needs) if (!byId.has(n)) wrong.push(`${t.id} needs ${n}, which doesn't exist.`);
    if (question) continue;
    if (!t.folders.length) wrong.push(`${t.id} has no folder.`);
    for (const f of t.folders) if (!f.endsWith('/') && !/\.\w+$/.test(f)) wrong.push(`${t.id}: ${f} is neither a folder nor a file.`);
    if (!/^Done when:$/m.test(t.text) || !/^Done when:\n\n?- /m.test(t.text)) wrong.push(`${t.id} has no "Done when" lines.`);
    if (gddHeadings) for (const r of t.read) if (!gddHeadings.includes(r)) wrong.push(`${t.id} says to read "${r}", which isn't a heading in the GDD.`);
  }
  const before = new Map();
  const earlier = (id, trail = []) => {
    if (trail.includes(id)) { wrong.push(`These wait for each other: ${[...trail, id].join(' > ')}.`); return new Set(); }
    if (before.has(id)) return before.get(id);
    const all = new Set();
    for (const n of byId.get(id)?.needs ?? []) { all.add(n); for (const e of earlier(n, [...trail, id])) all.add(e); }
    before.set(id, all);
    return all;
  };
  for (const t of tasks) earlier(t.id);
  // Two tasks may share a folder only if one always comes after the other.
  const inside = (a, b) => a.startsWith(b) || b.startsWith(a);
  for (let i = 0; i < tasks.length; i++) for (let j = i + 1; j < tasks.length; j++) {
    const a = tasks[i], b = tasks[j];
    if (before.get(a.id)?.has(b.id) || before.get(b.id)?.has(a.id)) continue;
    const both = a.folders.find(f => b.folders.some(g => inside(f, g)));
    if (both) wrong.push(`${a.id} and ${b.id} could run at the same time, and both change ${both}.`);
  }
  return [...new Set(wrong)];
}

/**
 * What an owner does next.
 * state: { done: Set of ids, doneToday: Set of ids, now: Date, pace: tasks a day or null,
 *          branches: [{ name, id, at: Date, stage, started, finished, today, failed: reason or null }] }
 */
export function next(tasks, state, owner, count = 1) {
  const jobs = [], byId = new Map(tasks.map(t => [t.id, t]));
  const mine = state.branches.filter(b => ownerOf(b.name) === owner && byId.has(b.id) && !state.done.has(b.id));
  // Work somebody else couldn't finish goes to Claude, ahead of anything new.
  if (owner === 'claude') for (const b of state.branches) if (b.stage === 'stuck' && byId.has(b.id) && !state.done.has(b.id)) jobs.push({ kind: 'HELP', task: byId.get(b.id), branch: b.name, why: `${ownerOf(b.name)} got stuck. docs/done/${b.id}.md on that branch says where.` });
  for (const b of mine) if (b.finished && b.failed) jobs.push({ kind: 'FIX', task: byId.get(b.id), branch: b.name, why: b.failed });
  for (const b of mine) {
    const hours = (state.now - b.at) / 3.6e6;
    if (!b.finished && b.stage !== 'stuck' && hours >= STALE_HOURS) jobs.push({ kind: 'RESUME', task: byId.get(b.id), branch: b.name, why: `Nothing was saved to it for ${Math.floor(hours)} hours.` });
  }
  const taken = new Set(state.branches.map(b => b.id));
  const list = tasks.filter(t => t.owner === owner && !state.done.has(t.id));
  const free = list.filter(t => !taken.has(t.id) && t.needs.every(n => state.done.has(n)));
  const today = new Set([...state.doneToday].filter(id => byId.get(id)?.owner === owner));
  for (const b of mine) if (b.today) today.add(b.id);
  const room = state.pace == null ? Infinity : Math.max(0, state.pace - today.size);
  for (const t of free.slice(0, room)) jobs.push({ kind: 'DO', task: t, branch: `${owner}/${t.id}` });
  if (jobs.length) return jobs.slice(0, count);
  let why = 'Every task on this list is done.';
  if (free.length) why = `Today's ${state.pace} tasks are taken. More open up after midnight Central.`;
  else if (list.length) {
    const blocked = list.filter(t => !taken.has(t.id));
    const missing = [...new Set(blocked.flatMap(t => t.needs.filter(n => !state.done.has(n))))];
    why = blocked.length ? `The other ${blocked.length} wait for ${missing.join(', ')}.` : 'The rest are being worked on or waiting to be merged.';
  }
  return [{ kind: 'NOTHING', why }];
}

/** One line per owner: how much is done, under way, ready and waiting. */
export function summary(tasks, state) {
  const taken = new Set(state.branches.map(b => b.id));
  return OWNERS.map(owner => {
    const list = tasks.filter(t => t.owner === owner), done = list.filter(t => state.done.has(t.id));
    const going = list.filter(t => !state.done.has(t.id) && taken.has(t.id));
    const ready = list.filter(t => !state.done.has(t.id) && !taken.has(t.id) && t.needs.every(n => state.done.has(n)));
    return { owner, total: list.length, done: done.length, going: going.length, ready: ready.length, waiting: list.length - done.length - going.length - ready.length };
  });
}
