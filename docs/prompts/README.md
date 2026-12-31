# What to paste where

The rules live in this repository, so these never have to change.

## Grok

A new automation, with **Build** selected, every hour:

```text
In a shell, run: cd /tmp && rm -rf pirate-skies && git clone -q --depth 50 https://github.com/tnauq/Pirate-Skies pirate-skies && cat pirate-skies/docs/prompts/grok.md
Then follow that file exactly, from step 1 to step 5. If the shell or the GitHub tool isn't there, say which one and stop.
```

## ChatGPT

In Codex, with the Pirate-Skies environment, at the start, middle and end of a shift:

```text
Take the next 3 tasks on ChatGPT's list, one after another. Follow AGENTS.md. Give each its own branch, named chatgpt/ and the task's number, and its own pull request.
```

## Claude

In the Pirate Skies project:

```text
Follow CLAUDE.md in tnauq/Pirate-Skies and work through Claude's list, two tasks at a time. After each merge, tell me in two sentences what I can now play.
```
