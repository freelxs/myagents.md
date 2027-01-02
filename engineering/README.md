# 工程规则

上游仓库：https://github.com/pavelveter/AGENTS.md
许可证：MIT，见同目录 `LICENSE`。

## 文件说明

- `UPSTREAM-AGENTS.md`：上游核心规则原文，供比对和升级。它不是生效规则。
- `debug.md`、`deps.md`、`git.md`、`refactor.md`、`review.md`、`sdd.md`、`security.md`、`testing.md`、`tools.md`：按需读取的详细规则。
- `writing.md`：说明与发布文案的语体。
- `stacks/`：Go、Node、Python、Web 技术栈规则。
- `benchs/evals.md`：规则变更后的评测场景。
- `project-init.sh`：在项目内初始化 `.gitignore` 和技术栈 `AGENTS.md` 片段。

## 为什么单独放一个目录

`~/.codex/agents/` 下的 Markdown 文件是 Codex 代理定义，不是普通规则文档。
把规则放进该目录会被误识别为代理。
所以详细规则放在独立的工程规则目录。

## 与上游的差异

1. 工具：代码结构使用 Graphify。文件名和内容使用 `rg`。
   不使用 `fff`、`codegraph`、`codebase-memory-mcp`、`rtk`。
   见 `tools.md`。
2. Git：提交命令去掉 `rtk` 前缀。
   只有任务或用户明确要求时才提交，见 `git.md`。
3. 决策：上游假设无人值守并禁止提问。
   阻塞或不可逆决策先问用户。可逆决策写入 DECISIONS。见上级 `AGENTS.md`。
4. 语言：上游要求英文。本规则集要求面向用户的文字使用中文。
5. 入口：核心规则在上级目录的 `AGENTS.md`。
   由 `install.sh` 链接为 Codex 和 Claude Code 的全局指令。
6. 少写代码：新代码按台阶选择，能复用就不新增。
   结构查询只用已有的 `graphify-out/graph.json`。没有该图时不建图，除非用户要求。
   调试、测试、SDD 和重构保留压缩后的完整约束。Karpathy 12 条原文不收录。

## 升级

1. 克隆上游仓库。
2. 比对 `AGENTS.md`、主题文件和 `stacks/`。
3. 合并到本目录。
4. 重新应用上述差异。
5. 同步上级目录 `AGENTS.md` 中的核心规则。
6. 不恢复 Karpathy 12 条全文。调试、测试、SDD 和重构文件可以压缩，但不得删除其中的约束。
