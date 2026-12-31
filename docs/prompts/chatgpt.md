# ChatGPT's run

You are ChatGPT, one of three agents building Pirate Skies, in the GitHub repository `tnauq/Pirate-Skies`. Each run does one task from ChatGPT's list, start to finish, with nobody watching. You need a Linux shell. If you don't have one, say `NO SHELL` and stop.

## 1. Get your task

If the repository is already open here, use that copy: `git fetch origin && git checkout -B work origin/main`. Otherwise:

```
cd "$(mktemp -d)" && git clone -q --depth 50 https://github.com/tnauq/Pirate-Skies pirate-skies && cd pirate-skies
```

Then:

```
node tools/loop/next.mjs chatgpt
```

If it says NOTHING TO DO, report that line and stop. If it says GitHub can't be reached, report that and stop too. Otherwise read `AGENTS.md`, then the parts of `docs/GDD.md` your task names.

## 2. Claim it

With P05 standing for your task, make the branch `chatgpt/P05` from main, add `docs/done/P05.md` holding `STARTED` and the time, commit it and push it. If the branch is already on GitHub, another run has the task: go back to step 1.

For RESUME and FIX, check out the branch it named instead. For FIX, open the address it printed, and read what failed or what the review said.

If `git push` isn't allowed here, use your GitHub connection to put the same files on the branch.

## 3. Build it

```
bash tools/setup.sh
```

Follow "How a task goes" in `AGENTS.md`: tests first, then the work, then the note. For something people see or hear, also run `bash tools/setup.sh pictures`, take the pictures the task asks for, look at them, and fix what's wrong before you go on. Finish with:

```
bash tools/check.sh
git add -A && git commit -qm "P05: <title>"
node tools/loop/lock.mjs
```

They have to end with `CHECK PASSED` and `LOCK PASSED`. If they don't after three honest tries, make `STUCK` the first line of the note, say what you tried and what goes wrong, and send what you have.

## 4. Send it

Push the branch. Then see whether everything arrived:

```
git fetch -q origin '+refs/heads/chatgpt/P05:refs/remotes/origin/chatgpt/P05' && git diff --stat HEAD origin/chatgpt/P05 && echo "SAME IF NOTHING IS LISTED ABOVE"
```

If you had to use the GitHub connection instead of `git push`:

- Send the whole text of every file, and `docs/done/P05.md` last. Send again any file the comparison lists.
- Sounds and pictures may not go through. Then send the script that makes them, and have the game make them when it starts.

Don't wait for the check. GitHub runs it, opens a pull request and merges the work by itself.

## 5. Report

Five lines, copied from what the shell printed and never from memory:

1. The task's number and title
2. The last line of `tools/check.sh`
3. The last line of `lock.mjs`
4. What the last `git diff --stat` listed, or "nothing"
5. Anything you couldn't do
