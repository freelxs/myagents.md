# Git rules

Commit only when the task or the user asks for a commit.
Do not push, merge, or rebase unless the task says so.
If the project has its own commit rules, follow them.

## Branch
Run `git branch --show-current`.
Commit on the current branch. Do not create a new branch unless the user explicitly asks.
Reason: internal review uses Gerrit. Each commit pushed to `refs/for/<branch>` becomes one review change, so a feature branch is not needed.
Write the branch name in the final report.

## Before you edit
git status
git diff
Existing user changes stay in the working tree. Do not stage them.

## Before you commit
git status
git diff
git diff --check
Review the staged diff. Stage only files of the current task.

## Forbidden
Never overwrite, revert, format, delete, stage, or commit existing user changes.
Never use `reset --hard`, `clean`, or force history rewrite.
To undo your own work, use `git revert` or edit the files back.

## Commit message
Title: one line, `type: summary`.
Types: feat, fix, refactor, chore, docs, test, perf, build, ci, style.
Use the most accurate type. Do not overuse `chore`.
The title is never a section header such as `WHAT WE DID:`.

Body:

WHAT WE DID:
- Exact changes.

WHY WE DID THIS:
- Reason.

VERIFICATION:
- Exact commands that passed with exit code 0.

Write the message to a file. Run `git commit -F <file>`.
Do not use `git commit -m` for a multi-line message.
If the repository has a `commit-msg` hook, follow its rules.
Do not assume that `make hooks-install` exists.

## Do not write in commits
- Names of AI, agents, models, prompts, or tools.
Use the local Git identity.
