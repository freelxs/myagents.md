# Tools

## Search
1. File names: `rg --files`.
2. File contents: `rg -n`.
3. Ignored files: `rg -n --no-ignore`.
4. Read the lines around a match. Do not read a whole large file.

If `rg` is missing, run `~/.agents/install.sh`.

## Call paths
Use Graphify when `graphify-out/graph.json` exists.
MCP tools: `query_graph`, `shortest_path`, `get_neighbors`.
CLI, when the MCP server is not running:

```bash
graphify path "<start>" "<end>"
graphify explain "<symbol>"
```

The graph can be old. If it disagrees with the source, read the source.
Do not build a graph unless the user asks.
If `graphify-out/graph.json` is absent, use `rg`.

## Do not use
- `fff` or `fff-mcp`. `rg` covers file names and file contents.
- `codegraph` and `codebase-memory-mcp`. Graphify replaces them.
- `rtk`. It compresses command output and can break code that parses JSON.
- `rea` on a source repository. Use it only for a published binary, installer, or firmware.

## General
- Search first. Read second. Edit third.
- Start narrow. Widen only when the result is empty.
- Read the callers before you edit a function, interface, schema, or config key.
- If a command returns an exit code other than 0, read the error before the next attempt.
