# Tools

## Choose the tool
1. Repositories with `.codegraph/`: `codegraph` for symbols, call paths, and change impact.
2. No `.codegraph/` directory: `codebase-memory-mcp`.
3. Find file names: fff MCP `find_files`.
4. Find file contents: fff MCP `grep` or `multi_grep`.
5. Search ignored files, or if a tool fails: `rg`, `rg --files`.
6. Read the lines around a match.

If a tool is missing, run `~/.agents/install.sh`.
If a tool fails, use the next tool in the list.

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

### codebase-memory-mcp

```bash
curl -fsSL https://raw.githubusercontent.com/DeusData/codebase-memory-mcp/main/install.sh \
  | bash -s -- --skip-config
codex mcp add codebase-memory-mcp -- "$HOME/.local/bin/codebase-memory-mcp"
```

`--skip-config` keeps the installer from rewriting `AGENTS.md`, hooks, and skills.
The binary goes to `~/.local/bin/codebase-memory-mcp`.
The installer refuses a group-writable install directory.

### codegraph

```bash
npm install -g @colbymchenry/codegraph
codex mcp add codegraph -- codegraph serve --mcp
```

CodeGraph needs an index per repository:

```bash
codegraph init .
```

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

## CodeGraph
CodeGraph works only when the repository has a `.codegraph/` directory.

- MCP tool: `codegraph_explore` answers most code questions in one call.
  It returns the relevant symbols' source and the call paths between them.
- Shell fallback: `codegraph explore "<symbol names or question>"`.
- Name a file or symbol in the query to read its current line-numbered source.

Rules:
- Check for `.codegraph/` before you use CodeGraph.
- The index can be old. If the source and the graph disagree, read the source.
- Dynamic calls and templates can be missing from the graph.
- Treat graph results as leads. Read the source before you edit.

## codebase-memory-mcp
Use this server when CodeGraph is not available, or when the question spans files,
services, documentation, configuration, or infrastructure.

- Check the index first with `index_status`.
  If the project is not indexed or the index is old, run `index_repository`.
- Callers or callees: `trace_path` with `function_name` and `direction`
  (`inbound` or `outbound`).
- Find symbols by name pattern, label, or meaning: `search_graph`.
- Module layout, routes, hotspots, cycles: `get_architecture` with `aspects`.
- Impact of uncommitted changes: `detect_changes`.
  Add `scope: "tests"` to find related tests.
- Graph-aware text search: `search_code`.
- Read one symbol or one file: `get_code_snippet`, `get_file_outline`.

Rules:
- Before you write "X does not exist" or "nothing calls X", run
  `check_index_coverage` for the paths.
  A clean result means only "no recorded gap". Read the source to confirm.
- Graph edges are static. Dynamic calls and templates can be missing.
- Treat graph results as leads. Read the source before you edit.
- Do not call `delete_project` unless the user asks.
- Do not call `index_repository` on every task. Reuse the index.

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
