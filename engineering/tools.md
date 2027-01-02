# Tools

## Choose the tool
1. Repository has `graphify-out/graph.json`: use the Graphify MCP tools `query_graph`, `shortest_path`, and `get_neighbors`. Do not use `codegraph` or `codebase-memory-mcp`.
2. No `graphify-out/graph.json`: do not build a graph unless the user asks. Find the symbol with `fff` or `rg`.
3. Find file names: fff MCP `find_files`.
4. Find file contents: fff MCP `grep` or `multi_grep`.
5. Search ignored files, or if a tool fails: `rg`, `rg --files`.
6. Read the lines around a match. Do not read a whole directory into context.

`rea` is only for a published binary, installer, or firmware. Do not use it on a source repository.

If a tool is missing, run `~/.agents/install.sh`.
If a tool fails, use the next tool in the list. Do not fall through to `rea`.

## Installation

`install.sh` checks each tool and installs it only when missing.
Run a single command here only when you repair one tool by hand.

### rg

```bash
sudo apt install ripgrep
```

macOS: `brew install ripgrep`.

### fff-mcp

```bash
curl -fsSL https://dmtrkovalenko.dev/install-fff-mcp.sh | bash
codex mcp add fff -- "$HOME/.local/bin/fff-mcp"
```

The binary goes to `~/.local/bin/fff-mcp`.
The installer pins a release and checks its SHA-256.

### Graphify

Requires `uv` or `pipx`, and Python 3.10 or newer. The PyPI name is `graphifyy`.
The CLI name is `graphify`. License: MIT.

```bash
uv tool install 'graphifyy[mcp]'
```

`install.sh` registers the MCP server as `python -m graphify.serve`.
That process reads `graphify-out/graph.json` from its working directory.
Do not run `graphify install`. It rewrites `~/.claude/CLAUDE.md`.
Do not build a graph unless the user asks.

### rtk

Do not install `rtk`.
It compresses command output and can break code that parses JSON.

## fff MCP
fff runs from `~/.local/bin/fff-mcp` as the Codex MCP server `fff`.
Codex can show the tool names with a server prefix. The tool names are:

- `find_files`: search file names. It does not search file contents.
  Keep the query short. One or two terms work best.
- `grep`: search file contents. Search for one bare identifier, not code syntax.
  Put constraints in the query, for example `*.go query` or `src/ query`.
- `multi_grep`: search contents for several patterns with OR logic.
  Pass the patterns in `patterns` and file constraints in `constraints`.

Rules:
- Use `find_files` when you do not know the file name.
- Use `grep` when you know one identifier.
- Use `multi_grep` for naming variants or several identifiers.
- Do not use complex regex unless you truly need alternation.
- Stop after two searches. Read the top result.
- fff does not search files that `.gitignore` excludes. Use `rg` for them.
- If you need more context, read the source file. Do not keep grepping.

## Graphify
Use Graphify for code structure. Do not use `codegraph` or `codebase-memory-mcp`.

The MCP server is `python -m graphify.serve`.
It loads `graphify-out/graph.json` at startup. If that file is missing, the server exits.
Tools: `query_graph`, `shortest_path`, `get_neighbors`, `get_node`.

Rules:
- Check for `graphify-out/graph.json` before you use Graphify.
- Do not build a graph unless the user asks.
- The graph can be old. If the source and the graph disagree, read the source.
- Dynamic calls and templates can be missing from the graph.
- Treat graph results as leads. Read the source before you edit.
- If the MCP server is not running, search with `fff` or `rg`. Do not start the server yourself unless the user asks.

## rg fallback
- Definition: `rg -n "func ParseConfig|def parse_config|function parseConfig"`
- Callers: `rg -n "\bparse_config\(" --glob '!*_test.*'`
- Config key: `rg -n "max_retries" --glob '*.{toml,yaml,yml,json}'`
- Ignored files: `rg -n --no-ignore "pattern" path/`

## General rules
- Search first. Read second. Edit third.
- Start narrow. Widen only when the result is empty.
- Do not read a whole large file. Read the lines around the match.
- Read the callers before you edit a function, interface, schema, or config key.
- If a command returns an exit code other than 0, read the error before the next attempt.
