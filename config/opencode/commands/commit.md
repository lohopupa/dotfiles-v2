---
description: Commit changes with proper conventional commit messages
agent: build
---

Review the current git diff and staged/unstaged changes.

Create properly formatted conventional commit messages following the convention:

## Commit message format:
`type(scope): description`

### Types:
- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, semicolons, etc.)
- `refactor`: Code refactoring
- `perf`: Performance improvements
- `test`: Test-related changes
- `chore`: Dependency updates, maintenance tasks

### Rules:
1. Use imperative mood in the subject line ("add" not "added" or "adds")
2. Do not capitalize the first letter of the subject line
3. Do not end the subject line with a period
4. Use the appropriate scope if applicable (e.g., `fix(nvim)`, `feat(hypr)`)
5. If there are multiple unrelated changes, create separate commits for each

### Context-aware scope:
- If changes involve neovim config files → use `nvim`
- If changes involve hyprland config → use `hypr`
- If changes involve git config → use `git`
- If changes involve zsh/config → use `zsh`
- If changes involve shell scripts → use `scripts`
- If changes involve python code → use `python`
- If changes involve general fixes → use `fix`
- If changes involve bug fixes → use `bug`

Review all changes and create commits with appropriate messages. Ask for confirmation before committing if there are multiple commits or if the changes are significant.

Run `git status` and `git diff` to understand what needs to be committed.

If there are no changes, inform the user.
