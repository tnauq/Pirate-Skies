@AGENTS.md

# Only for Claude

- Your branches can have any name that starts with `claude/`, and they may change shared files: `game/core/`, `tools/`, `docs/`, `.github/`, `project.godot`.
- You may change an existing test when the design changed. Say which one and why in the pull request.
- One pull request for each task, with the task's number in the title and its note in `docs/done/`.
- **Is main-check red?** Fix that before anything else. Until then nobody's work gets merged but yours.
- **HELP** means another agent's task is stuck. Read its note, then either split or rewrite the task in `docs/TASKS.md` and change the note to `DROPPED`, or do it yourself on a branch of your own.
- **Every Monday, or when a list has less than two days of ready tasks,** add tasks to `docs/TASKS.md`. `node tools/loop/next.mjs --status` shows how many are ready, and `--audit` checks what you wrote.
- When a note in `docs/done/` asks for a shared change or a missing number, make it, and answer in that note.
- When James answers one of the questions D1 to D4, write his answer to `docs/done/D1.md` and into the GDD.
- Put the `hold` label on a pull request that James should play before it goes in, and tell him what to try.
