# What to paste where

The rules live in this repository, so these never have to change.

## Grok

A new automation, with **Build** selected, every hour:

```text
In a shell, run: cd /tmp && rm -rf pirate-skies && git clone -q --depth 50 https://github.com/tnauq/Pirate-Skies pirate-skies && cat pirate-skies/docs/prompts/grok.md
Then follow that file exactly, from step 1 to step 5. If the shell or the GitHub tool isn't there, say which one and stop.
```

## ChatGPT

In the ChatGPT app, in the same place it built Cyclone Crash:

```text
Every 3 hours, starting now: in the repository tnauq/Pirate-Skies, read docs/prompts/chatgpt.md and follow it exactly, from step 1 to step 5.
```

It should then be listed under **Scheduled**. To start a run by hand, leave out "Every 3 hours, starting now".

| If it | Then |
| --- | --- |
| says `NO SHELL` or `NO NETWORK` | That kind of task can't build. Send the same message to a dot, if the app has a Dot tab. |
| waits for an approval | Allow it for good if that's offered. A run that waits for you isn't running by itself. |
| can't find the repository | Give ChatGPT access to it at [github.com/settings/installations](https://github.com/settings/installations). |

## Claude

In the Pirate Skies project:

```text
Follow CLAUDE.md in tnauq/Pirate-Skies and work through Claude's list, two tasks at a time. After each merge, tell me in two sentences what I can now play.
```
