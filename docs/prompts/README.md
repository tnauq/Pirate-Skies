# What to paste where

The rules live in this repository, so these never have to change.

## Grok

A new automation, with **Build** selected, every hour:

```text
In a shell, run: cd /tmp && rm -rf pirate-skies && git clone -q --depth 50 https://github.com/tnauq/Pirate-Skies pirate-skies && cat pirate-skies/docs/prompts/grok.md
Then follow that file exactly, from step 1 to step 5. If the shell or the GitHub tool isn't there, say which one and stop.
```

## ChatGPT

One line, wherever ChatGPT can run code. Every three hours by itself, or by hand:

```text
In the repository tnauq/Pirate-Skies, read docs/prompts/chatgpt.md and follow it exactly, from step 1 to step 5.
```

## Claude

In the Pirate Skies project:

```text
Follow CLAUDE.md in tnauq/Pirate-Skies and work through Claude's list, two tasks at a time. After each merge, tell me in two sentences what I can now play.
```
