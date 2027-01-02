# agent 规则集

一套可直接使用的 AI 编码规则。
面向 Codex 与 Claude Code。
本目录是分享包。安装把内容写入 `~/.agents`，各工具目录只保留链接。

## 安装

在本目录执行：

```bash
bash install.sh
```

脚本幂等。它做五件事：

1. 把本目录内容安装到 `~/.agents`。内容一致时跳过，冲突内容先备份。
2. 只安装缺失的工具：`rg`、`fff-mcp`。Graphify（PyPI 包名 `graphifyy[mcp]`）每次运行都更新到最新版。
3. 注册 Codex MCP 服务 `fff`、`graphify`。已有的 `codegraph` 与 `codebase-memory-mcp` 注册会被移除。
4. 把 `~/.agents/AGENTS.md` 链接为 `~/.codex/AGENTS.md` 和 `~/.claude/CLAUDE.md`。
5. 安装 Ponytail、Matt Pocock's Skills 的远程默认分支最新提交，以及 Graphify 当前版本里的 `skill.md`。技能写入 `~/.agents/skills/`，再链接到 `~/.claude/skills/` 和 `~/.codex/skills/`。`~/.codex/rules` 链接到 `~/.agents`。

检测到 fx（PATH 中有 `fx`，或已有 `~/.fx`）时，另把 `~/.fx/AGENTS.md` 链接到同一实体。
fx 原生读取 `~/.agents/skills/`，技能无需额外链接。

已有的 `rg` 和 `fff-mcp` 会跳过。已有同名 MCP 服务会跳过。
远程默认分支 HEAD 未变时，Ponytail 和 Matt Pocock's Skills 会跳过。同名技能没有 `.myagents-upstream` 标记时跳过，不覆盖。
内容一致的同名技能目录会备份后替换为链接；内容不一致时跳过并报告。

## 规则生效范围

- `AGENTS.md`：Codex 与 Claude Code 的全局指令。
- `engineering/`：按需读取的详细规则，路径为 `~/.agents/engineering/`，也可经 `~/.codex/rules/engineering/` 读取。
- `skills/`：技能实体。两个工具目录里的同名条目都是指向这里的链接。

修改 `~/.agents` 下的文件立即生效。
更新分享包后重新运行安装脚本即可同步。

## 安装脚本不做什么

- 不修改 `~/.codex/config.toml` 里已有的内容。
- 不修改 `~/.codex/hooks.json`。
- 不运行 `codex plugin add`。因此不安装 Ponytail 的生命周期钩子。
- 不运行 `graphify install`。该命令会改写 `~/.claude/CLAUDE.md`，而本脚本把该文件链接到 `~/.agents/AGENTS.md`。
- 不删除已安装的 `codegraph` 或 `codebase-memory-mcp` 二进制。
- 不安装 `rtk`。它压缩命令输出，可能破坏依赖 JSON 输出的代码。
- 没有 `uv` 和 `pipx` 时，不安装 Graphify。

## 迁移已有配置

如果电脑上已有全局指令，安装脚本先把它改名保留：

```text
~/.codex/AGENTS.md     -> ~/.codex/AGENTS.md.bak-<时间戳>
~/.claude/CLAUDE.md    -> ~/.claude/CLAUDE.md.bak-<时间戳>
```

原有内容不会丢失。
技能目录与 `~/.codex/rules` 的实体同样先备份到 `~/.agents-backup-<时间戳>/` 再替换。

## 卸载

```bash
rm ~/.codex/AGENTS.md ~/.claude/CLAUDE.md
rm ~/.codex/rules
find ~/.claude/skills ~/.codex/skills -maxdepth 1 -type l -lname "$HOME/.agents/skills/*" -delete
codex mcp remove fff
codex mcp remove graphify
```

工具二进制和项目索引默认保留。需要时再单独删除。

## 目录

```text
分享包/
├── install.sh
├── AGENTS.md
├── README.md
├── skills/          # 可选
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
    ├── karpathy.md
    ├── writing.md
    ├── UPSTREAM-AGENTS.md
    ├── LICENSE
    ├── project-init.sh
    ├── benchs/evals.md
    └── stacks/{go,node,python,web}.md
```

## 来源

- Karpathy Guidelines 12 Rules。
- pavelveter/AGENTS.md：https://github.com/pavelveter/AGENTS.md（MIT）
- 少写代码的台阶来自 Ponytail：https://github.com/DietrichGebert/ponytail（MIT）
- 动手前写明范围和完成标准，来自 Matt Pocock's Skills 的对齐做法：https://github.com/mattpocock/skills
- 代码结构查询使用 Graphify，替代 `codegraph` 与 `codebase-memory-mcp`：https://github.com/Graphify-Labs/graphify （MIT）
- Ponytail 跟随仓库默认分支最新提交：https://github.com/DietrichGebert/ponytail （MIT）
- Matt Pocock's Skills 跟随仓库默认分支最新提交：https://github.com/mattpocock/skills （MIT）
