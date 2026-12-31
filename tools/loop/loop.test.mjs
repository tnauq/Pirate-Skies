// Run with: node --test tools/loop/loop.test.mjs
import test from 'node:test';
import assert from 'node:assert/strict';
import { audit, idIn, next, ownerOf, parse, summary } from './tasks.mjs';
import { problems } from './lock.mjs';
import { decide } from './merge.mjs';
import { counts, isFinished, newest, stage } from './repo.mjs';

const card = (id, owner, needs, folder, title = 'Something') => `### ${id} ${title}\n\n- **Owner:** ${owner}\n- **Needs:** ${needs}\n- **Folder:** \`${folder}\`\n- **Read:** The ship\n\nBuild:\n\n- A thing.\n\nDone when:\n\n- It works.\n`;
const list = parse(['# Tasks', card('P01', 'Claude', 'nothing', 'game/ship/'), card('P02', 'Grok', 'nothing', 'game/hull/'), card('P03', 'Grok', 'P01, P02', 'game/ram/'),
  card('P04', 'ChatGPT', 'nothing', 'game/sky/'), card('P05', 'Grok', 'nothing', 'game/chart/'), '### D1 How far?\n\n- **Owner:** James\n- **Needs:** P03\n'].join('\n'));
const now = new Date('2026-12-31T18:00:00Z'), ago = h => new Date(now - h * 3.6e6);
const branch = (name, more = {}) => ({ name, id: idIn(name), at: ago(0.5), started: true, finished: true, today: true, failed: null, ...more });
const state = (more = {}) => ({ done: new Set(), doneToday: new Set(), branches: [], now, pace: 10, ...more });
const kinds = jobs => jobs.map(j => `${j.kind} ${j.task?.id ?? ''}`.trim());

test('finds the task number in a branch name', () => {
  assert.equal(idIn('grok/P07-hull'), 'P07');
  assert.equal(idIn('grok/P107'), 'P107');
  assert.equal(idIn('claude/project-thread-4hp7c7'), null);
  assert.equal(idIn('chatgpt/fix-P12_sound'), 'P12');
});
test('reads a task', () => {
  const t = list.find(x => x.id === 'P03');
  assert.deepEqual([t.owner, t.needs, t.folders, t.read], ['grok', ['P01', 'P02'], ['game/ram/'], ['The ship']]);
  assert.match(t.text, /^### P03[\s\S]*It works\.$/);
});
test('a sound list has nothing wrong with it', () => assert.deepEqual(audit(list, ['The ship']), []));
test('the audit finds mistakes', () => {
  const bad = parse([card('P01', 'Grok', 'P02', 'game/a/'), card('P02', 'Grok', 'P01', 'game/b/'), card('P03', 'Bob', 'P99', 'game/c/'), card('P04', 'Grok', 'nothing', 'game/d/'), card('P05', 'ChatGPT', 'nothing', 'game/d/sub/')].join('\n'));
  const text = audit(bad, ['Elsewhere']).join('\n');
  for (const want of [/wait for each other/, /P03 has no owner/, /needs P99/, /P04 and P05 could run at the same time/, /isn't a heading/]) assert.match(text, want);
});
test('gives the first free task whose needs are met', () => {
  assert.deepEqual(kinds(next(list, state(), 'grok')), ['DO P02']);
  assert.deepEqual(kinds(next(list, state(), 'grok', 5)), ['DO P02', 'DO P05']);
  assert.deepEqual(kinds(next(list, state({ done: new Set(['P01', 'P02']) }), 'grok')), ['DO P03']);
});
test('skips a task somebody has started', () => assert.deepEqual(kinds(next(list, state({ branches: [branch('grok/P02')] }), 'grok')), ['DO P05']));
test('a broken branch comes first, even when the day is full', () => {
  const b = branch('grok/P02', { failed: 'The check failed.' });
  assert.deepEqual(kinds(next(list, state({ branches: [b], pace: 1 }), 'grok', 3)), ['FIX P02']);
});
test('a branch left alone for hours is picked up again', () => {
  assert.deepEqual(kinds(next(list, state({ branches: [branch('grok/P02', { finished: false, at: ago(4) })] }), 'grok')), ['RESUME P02']);
  assert.deepEqual(kinds(next(list, state({ branches: [branch('grok/P02', { finished: false, at: ago(1) })] }), 'grok')), ['DO P05']);
});
test('stops at the daily pace', () => {
  const [job] = next(list, state({ pace: 1, doneToday: new Set(['P02']), done: new Set(['P02']) }), 'grok');
  assert.equal(job.kind, 'NOTHING'); assert.match(job.why, /Today's 1 tasks are taken/);
});
test('says what the rest are waiting for', () => {
  const [job] = next(list, state({ done: new Set(['P02', 'P05']) }), 'grok');
  assert.match(job.why, /wait for P01/);
});
test('counts everybody', () => assert.deepEqual(summary(list, state({ done: new Set(['P02']), branches: [branch('grok/P05')] })).at(-1), { owner: 'grok', total: 3, done: 1, going: 1, ready: 0, waiting: 1 }));

const hull = list.find(t => t.id === 'P02'), file = (path, status = 'A', added = []) => ({ path, status, added });
test('a branch that keeps to its folder passes', () => assert.deepEqual(problems([file('game/hull/hull.gd'), file('game/hull/hull.gd.uid'), file('tests/hull/test_hull.gd', 'A', ['\tequal(hull.pressure, 2.0, "pressure")']), file('docs/done/P02.md')], hull, 'grok/P02'), []));
test('changing, removing or gutting an existing test is refused', () => {
  assert.match(problems([file('tests/hull/test_hull.gd', 'M')], hull, 'grok/P02')[0], /already exists/);
  assert.match(problems([file('tests/core/test_tune.gd', 'D')], hull, 'grok/P02')[0], /already exists/);
});
test('a check that can\'t fail is refused, from anybody', () => {
  for (const line of ['\tcheck(true, "x")', '\tcheck(a == b or true, "x")', '  check("x", true || a === b)', '\tequal(1, 1, "x")', '\tequal(hull.pressure, hull.pressure, "x")']) {
    assert.match(problems([file('tests/hull/test_new.gd', 'A', [line])], hull, 'grok/P02')[0] ?? '', /can't fail/, line);
    assert.match(problems([file('tests/hull/test_new.gd', 'M', [line])], null, 'claude/thread-1')[0] ?? '', /can't fail/, line);
  }
  assert.deepEqual(problems([file('tests/hull/test_new.gd', 'A', ['\tcheck(hull.sunk, "it sank")', '\tequal(a.size(), b.size(), "sizes")', '\tvar ok: bool = true'])], hull, 'grok/P02'), []);
});
test('shared files and other folders are refused', () => {
  assert.match(problems([file('.github/workflows/check.yml', 'M')], hull, 'grok/P02')[0], /shared/);
  assert.match(problems([file('game/core/tune.json', 'M')], hull, 'grok/P02')[0], /shared/);
  assert.match(problems([file('game/hullabaloo/x.gd')], hull, 'grok/P02')[0], /outside P02's folder/);
});
test('nobody takes a task from another list', () => assert.match(problems([], hull, 'chatgpt/P02')[0], /grok's list/));
test('Claude may change shared files', () => assert.deepEqual(problems([file('game/core/tune.json', 'M'), file('tests/core/test_tune.gd', 'M')], null, 'claude/thread-1'), []));

const ready = (more = {}) => ({ branch: 'grok/P02', finished: true, wrong: [], at: ago(2), check: { state: 'success', at: ago(1) }, pr: null, mainRed: false, now, ...more });
const pr = (more = {}) => ({ draft: false, labels: [], fork: false, conflicts: false, comments: [], ...more });
test('merges finished, checked work, with or without a pull request', () => { assert.equal(decide(ready({ branch: 'chatgpt/P04' })).merge, true); assert.equal(decide(ready()).merge, true); assert.equal(decide(ready({ branch: 'chatgpt/P04', pr: pr() })).merge, true); });
test('holds everything that isn\'t ready', () => {
  const bot = { user: { type: 'Bot' }, author_association: 'NONE', created_at: ago(1.5).toISOString() };
  for (const [more, why] of [[{ finished: false }, /worked on/], [{ wrong: ['x'] }, /Locked/], [{ check: { state: 'failure', at: ago(1) } }, /failed/], [{ check: { state: 'none', at: ago(1) } }, /hasn't been checked/],
    [{ mainRed: true }, /main is broken/], [{ pr: pr({ draft: true }) }, /draft/], [{ pr: pr({ labels: ['hold'] }) }, /hold/], [{ pr: pr({ fork: true }) }, /somebody else/], [{ pr: pr({ conflicts: true }) }, /clashes/],
    [{ pr: pr({ comments: [bot] }) }, /1 review comment/], [{ pr: pr(), check: { state: 'success', at: ago(0.1) } }, /24 more minutes/], [{ branch: 'claude/thread-1' }, /No pull request/], [{ branch: 'someone/P02' }, /Not one of/]]) {
    const d = decide(ready(more)); assert.equal(d.merge, false); assert.match(d.why, why);
  }
});
test('a stranger\'s comment and an answered one don\'t hold it', () => {
  const stranger = { user: { type: 'User' }, author_association: 'NONE', created_at: ago(1).toISOString() }, answered = { user: { type: 'Bot' }, author_association: 'NONE', created_at: ago(3).toISOString() };
  assert.equal(counts(stranger), false);
  assert.equal(decide(ready({ pr: pr({ comments: [stranger, answered] }) })).merge, true);
});
test('a fix from Claude goes in while main is broken', () => assert.equal(decide(ready({ branch: 'claude/thread-1', pr: pr(), mainRed: true })).merge, true));
test('a stuck task goes to Claude and isn\'t offered to its owner again', () => {
  const s = state({ branches: [branch('grok/P02', { finished: false, stage: 'stuck', at: ago(9) })] });
  assert.deepEqual(kinds(next(list, s, 'grok')), ['DO P05']);
  assert.deepEqual(kinds(next(list, s, 'claude', 2)), ['HELP P02', 'DO P01']);
});
test('reads what a note says', () => assert.deepEqual(['STARTED now', 'STUCK\nwhy', 'DROPPED: trial', '# P02\nStuck on nothing.', ' ', null].map(stage), ['started', 'stuck', 'dropped', 'finished', null, null]));
test('a note that only says STARTED isn\'t finished', () => { assert.equal(isFinished('STARTED 2026-12-31'), false); assert.equal(isFinished('# P02\nDone.'), true); assert.equal(isFinished(null), false); });
test('codex/ branches are ChatGPT\'s', () => { assert.equal(ownerOf('codex/P05-look'), 'chatgpt'); assert.deepEqual(problems([file('game/sky/x.gd')], list.find(t => t.id === 'P04'), 'codex/anything'), []); });
test('a skipped check doesn\'t hide the one that ran', () => {
  const runs = [{ name: 'check', conclusion: 'success', started_at: '2026-12-31T10:00:00Z' }, { name: 'check', conclusion: 'skipped', started_at: '2026-12-31T10:05:00Z' }, { name: 'other', conclusion: 'failure', started_at: '2026-12-31T11:00:00Z' }];
  assert.equal(newest(runs, 'check').conclusion, 'success'); assert.equal(newest([], 'check'), null);
});
