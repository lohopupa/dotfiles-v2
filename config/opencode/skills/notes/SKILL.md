---
name: notes
description: Interact with the Memos notes app binary
---

# Notes (Memos CLI)

This skill provides instructions for interacting with the Memos CLI notes application, located at `/home/lohopupa/.local/bin/notes`.

## Binary Location

```
/home/lohopupa/.local/bin/notes
```

## Usage

All commands should use the full path to the binary:

```
/home/lohopupa/.local/bin/notes <command> [arguments]
```

## Preferred LLM Operations (no editor opens)

These are the recommended operations for LLM use since they don't open an editor:

### Read raw memo content
```
/home/lohopupa/.local/bin/notes raw <index|id>
```
Output raw memo content to stdout. Use `-o json` to get the raw text without formatting.

### Write memo from stdin (create or update)
```
echo '<content>' | /home/lohopupa/.local/bin/notes write [index|id]
```
Create a new memo or update an existing one by piping content through stdin. If an index or ID is provided, it updates that memo. Without an index/ID, it creates a new memo.

## Available Commands

### Create a memo (opens editor — avoid for LLM use)
```
notes new [text]
```
Create a new memo. If no text is provided, it opens the configured editor. Prefer `write` instead.

### List memos
```
notes ls [query]
```
List memos, optionally filtering with a query.

### View memo details (opens editor — use `raw` instead)
```
notes get <index|id>
```
Show memo details and attachments. Prefer `raw <index|id>` for LLM use.

### Edit memo (opens editor — avoid for LLM use)
```
notes edit <index|id>
```
Edit memo content. Prefer `write` instead.

### Delete memo
```
notes delete <index|id>
```
Delete a memo by index or ID.

### Attach file to memo
```
notes attach <index|id> <file>
```
Attach a file to an existing memo.

### Archive / restore memos
```
notes archive <index|id>
notes archived [query]
notes unarchive <index|id>
```
Archive memos, list archived memos, or restore archived memos.

### Tags
```
notes tags
```
List all tags.

### Aliases
```
notes alias <name> [command...]
notes aliases
```
Create or view aliases, or list all aliases.

### Authentication
```
notes auth
```
Authenticate and show authentication status.

### Config
```
notes config <key=value>
```
Set configuration values (instance_url, access_token, editor, relative_time).

## Output Flags

- `-o, --output format` — Output format: `table` | `json` | `plain` (default: `table`)
- `-q, --quiet` — Suppress non-essential output

## Guidelines

- **Use `raw <index|id>`** to read memo content (instead of `get` or `edit`)
- **Use `write` with stdin** to create or update memos (instead of `new` or `edit`)
- Use `-o json` when you need structured, parsable output (e.g., finding memo IDs)
- Use `-o plain` for clean, readable output without formatting
- When searching for specific memos, use `notes ls` with a query term
- When a memo ID or index is needed, use `notes ls -o json` to find it
- Always use the full binary path when running notes commands