# agent 规则集

一套可直接使用的 AI 编码规则。
面向 Codex 与 Claude Code。
本目录是分享包。安装把内容写入 `~/.agents`，各工具目录只保留链接。

## 安装

在本目录执行：

```bash
bash install.sh
```

脚本幂等。它做这些事：

1. 把本目录内容安装到 `~/.agents`。内容一致时跳过，冲突内容先备份。
2. 只安装缺失的 `rg`。Graphify（PyPI 包名 `graphifyy[mcp]`）每次运行都更新到最新版。
3. 注册 Codex MCP 服务 `graphify`。不注册 `fff`、`codegraph`、`codebase-memory-mcp`。
4. 把 `~/.agents/AGENTS.md` 链接为 `~/.codex/AGENTS.md` 和 `~/.claude/CLAUDE.md`。
5. 安装 Ponytail、Matt Pocock's Skills 的远程默认分支最新提交，以及 Graphify 当前版本里的 `skill.md`。技能写入 `~/.agents/skills/`，再链接到 `~/.claude/skills/` 和 `~/.codex/skills/`。`~/.codex/rules` 链接到 `~/.agents`。

检测到 fx（PATH 中有 `fx`，或已有 `~/.fx`）时，另把 `~/.fx/AGENTS.md` 链接到同一实体。
fx 原生读取 `~/.agents/skills/`，技能无需额外链接。

本包只注册 Graphify MCP。
本包不内置第三方技能原文。安装脚本从上游安装并更新写作技能、Ponytail 和 Matt Pocock's Skills。
已有的 `rg` 会跳过。已有同名 MCP 服务会跳过。
远程默认分支 HEAD 未变时，Ponytail 和 Matt Pocock's Skills 会跳过。同名技能没有 `.myagents-upstream` 标记时跳过，不覆盖。

## 规则生效范围

- `AGENTS.md`：Codex 与 Claude Code 的全局指令。
- `engineering/`：按需读取的详细规则，路径为 `~/.agents/engineering/`，也可经 `~/.codex/rules/engineering/` 读取。
- `~/.agents/skills/`：本包管理的三项写作技能和其他个人技能。

## 可选写作技能

这些技能不是因为模型不会写作而保留。它们提供可复用的明确规范，模型原生能力不能替代受控词表、固定术语、特定验证格式或可重复调用的项目风格。

- `simple-english`：面向清晰英文写作，并可按需启用 ASD-STE100 受控写作规则。模型能写简明英文，但不保证符合 STE 的具体规则。
- `tech-doc-style-chinese`：用于中文技术文档、产品介绍、API 文档和界面文案，包含术语、事实保留及中文排版规则。通用中文能力不等于遵循这套项目规范。
- `ste-zh`（安装名 `ste`）：按 ASD-STE100 原则组织中文用户汇报，要求固定状态词、明确验证证据和特定报告结构。模型能用中文汇报，但没有这套专用规则就不能保证符合它。

运行 `bash install.sh` 时，脚本会安装缺失技能，并获取上游更新。
脚本需要 Node.js、`npx` 和网络连接。
技能安装到全局范围，并链接给 Codex 与 Claude Code。

- `https://github.com/AminBlg/SimpleEnglish`
- `https://github.com/Fenng/tech-doc-style-chinese`
- `https://github.com/dualface/ste-zh`

脚本不会删除这些技能。需要卸载时运行：

```bash
npx skills remove --global simple-english tech-doc-style-chinese ste
```

修改 `~/.agents` 下的文件立即生效。
更新分享包后重新运行安装脚本即可同步。

## 安装脚本不做什么

- 不修改 `~/.codex/config.toml` 里已有的 MCP 服务。
- 不执行 `codex mcp remove`。
- 不修改 `~/.codex/hooks.json`。
- 不安装 `fff-mcp`、`codegraph`、`codebase-memory-mcp`。
- 不删除本包没有的本地技能。
- 不运行 `codex plugin add`。因此不安装 Ponytail 的生命周期钩子。
- 不运行 `graphify install`。该命令会改写 `~/.claude/CLAUDE.md`，而本脚本把该文件链接到 `~/.agents/AGENTS.md`。
- 不删除已安装的 `codegraph` 或 `codebase-memory-mcp` 二进制。
- 不安装 `rtk`。它压缩命令输出，可能破坏依赖 JSON 输出的代码。
- 没有 `uv` 和 `pipx` 时，不安装 Graphify。

已注册的旧搜索 MCP 需要你手动移除：

```bash
codex mcp remove fff
codex mcp remove codegraph
codex mcp remove codebase-memory-mcp
```

## 迁移已有配置

如果电脑上已有全局指令，安装脚本先把它改名保留：

```text
~/.codex/AGENTS.md     -> ~/.codex/AGENTS.md.bak-<时间戳>
~/.claude/CLAUDE.md    -> ~/.claude/CLAUDE.md.bak-<时间戳>
```

原有全局指令不会丢失。
`~/.codex/rules` 若不是指向 `~/.agents` 的链接，先备份再替换。
本脚本不会删除个人技能。它会安装或更新上述三项写作技能。

## 卸载

```bash
rm ~/.codex/AGENTS.md ~/.claude/CLAUDE.md
rm ~/.codex/rules
find ~/.claude/skills ~/.codex/skills -maxdepth 1 -type l -lname "$HOME/.agents/skills/*" -delete
codex mcp remove graphify
```

若这些 MCP 仍在，再执行上一节的 `codex mcp remove`。
工具二进制和项目索引默认保留。需要时再单独删除。
卸载本规则集不会自动移除三个写作技能。需要时运行上面的 `skills remove` 命令。

## 目录

```text
分享包/
├── install.sh
├── AGENTS.md
├── README.md
└── engineering/
    ├── README.md
    ├── tools.md
    ├── debug.md
    ├── deps.md
    ├── git.md
    ├── refactor.md
    ├── review.md
    ├── sdd.md
    ├── security.md
    ├── testing.md
    ├── writing.md
    ├── UPSTREAM-AGENTS.md
    ├── LICENSE
    ├── project-init.sh
    ├── benchs/evals.md
    └── stacks/{go,node,python,web}.md
```

## 来源

- Karpathy-inspired 12 条规则。全文不再收录。最小改动、先读再写、验证、遵循项目约定、冲突处理和如实报告等要求已精简写入 `AGENTS.md`。阶段汇报规则保留；固定 token 预算不保留，以免落后于当前模型的上下文配置。
- pavelveter/AGENTS.md：https://github.com/pavelveter/AGENTS.md（MIT）
- 少写代码的台阶来自 Ponytail：https://github.com/DietrichGebert/ponytail（MIT）
- 动手前写明范围和完成标准，来自 Matt Pocock's Skills 的对齐做法：https://github.com/mattpocock/skills
- 代码结构查询使用 Graphify，替代 `codegraph` 与 `codebase-memory-mcp`：https://github.com/Graphify-Labs/graphify （MIT）
- Ponytail 跟随仓库默认分支最新提交：https://github.com/DietrichGebert/ponytail （MIT）
- Matt Pocock's Skills 跟随仓库默认分支最新提交：https://github.com/mattpocock/skills （MIT）
