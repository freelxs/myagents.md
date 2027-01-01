# Tools

## Search
1. File names: `rg --files`.
2. File contents: `rg -n`.
3. Ignored files: `rg -n --no-ignore`.
4. Read the lines around a match. Do not read a whole large file.

If `rg` is missing, run `~/.agents/install.sh`.

## Call paths
Use this only when the repository already has a `.codegraph/` directory:

```bash
codegraph explore "<symbol or question>"
codegraph callers <symbol>
codegraph callees <symbol>
```

The index can be old. If it disagrees with the source, read the source.
Do not run `codegraph init` unless the user asks.
If `.codegraph/` is absent, use `rg`.

## Do not use
- `fff` or `fff-mcp`. `rg` covers file names and file contents.
- The `codegraph` MCP server. The CLI above covers an existing index.
- `codebase-memory-mcp`. It duplicates `rg` and `codegraph`.
- `rtk`. It compresses command output and can break code that parses JSON.

## General
- Search first. Read second. Edit third.
- Start narrow. Widen only when the result is empty.
- Read the callers before you edit a function, interface, schema, or config key.
- If a command returns an exit code other than 0, read the error before the next attempt.
