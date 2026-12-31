# The loop

Claude, ChatGPT and Grok build the game side by side, each from its own list in [TASKS.md](TASKS.md).

| Who | Starts how | Pace to begin with | What limits it |
| --- | --- | --- | --- |
| Claude | You, in the Pirate Skies project | 2 tasks at once | Weekly, and every five hours |
| ChatGPT | You, in Codex: three batches a day | 3 tasks a batch | Weekly, and every five hours |
| Grok | An hourly automation | 10 tasks a day | Weekly |

## What happens by itself

1. The agent claims a task, builds it, tests it and pushes a branch.
2. **Check** tests it again on a clean machine. The test lock refuses a branch that touched an old test, a shared file or another task's folder.
3. **Merge** puts it into main once the check has passed and the review has had half an hour. Review comments hold it until the next change.
4. **Publish** tests main and puts the new version on the web page. If that fails, only Claude's fixes go in until it's green.

To stop one pull request, put the `hold` label on it. To stop everything, turn off **Merge** under Actions.

## Getting near 100% of each plan

Look once a day, at the same time.

1. **Where will it finish?** Divide the % used by the share of its week that has passed. At 40% used with half the week gone, it finishes at 80%.
2. **New pace** = old pace x 95 / that number. So 10 a day finishing at 80% becomes 12.
3. Change the number in [PACE.json](PACE.json). Grok's next run follows it. For the other two it's a reminder.
4. Is a list almost empty? `next.mjs --status` says how many tasks are ready. Ask Claude for more before you raise that pace.
5. Save last-day burns for Grok. Start the other two's two days early, because they also have a five-hour limit.

The first week is for measuring. A finish anywhere from 80% to 100% is fine.

Write down each day here, so there's something to go by:

| Day | Claude % | ChatGPT % | Grok app % | Grok Bot % | Tasks merged |
| --- | --- | --- | --- | --- | --- |
