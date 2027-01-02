#!/usr/bin/env bash
# 把本目录的规则安装到 ~/.agents，并链接到 Codex 与 Claude Code。
# 幂等：内容一致时跳过；已有内容先备份再替换。
# 不安装、不注册 fff、codegraph、codebase-memory-mcp。
# 使用 skills CLI 安装并更新三个上游写作技能。
# 不删除第三方技能。

set -euo pipefail

SRC_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.agents"
AGENTS_SRC="$INSTALL_DIR/AGENTS.md"
STAMP="$(date +%Y%m%d-%H%M%S)"
PONYTAIL_REPO="DietrichGebert/ponytail"
MATT_REPO="mattpocock/skills"

info() { printf '\033[1;34m%s\033[0m\n' "$*"; }
ok() { printf '\033[1;32m%s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m%s\033[0m\n' "$*"; }
die() { printf '\033[1;31m错误: %s\033[0m\n' "$*" >&2; exit 1; }

FAILED=()

# 单项失败不中断安装。规则链接必须建立，工具问题留到结尾统一报告。
attempt() {
  local label="$1"
  shift
  if "$@"; then
    return 0
  fi
  FAILED+=("$label")
  warn "未完成: $label。可以稍后手动重试。"
}

[[ -f "$SRC_DIR/AGENTS.md" ]] || die "缺少规则文件: $SRC_DIR/AGENTS.md"

## 安装规则内容到 ~/.agents

install_tree() {
  local src="$1" dst="$2" backup_name="$3"
  [ -e "$src" ] || return 0
  if [ -e "$dst" ] && diff -rq "$src" "$dst" >/dev/null 2>&1; then
    return 0
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$HOME/.agents-backup-$STAMP"
    warn "保留原内容: $dst -> $HOME/.agents-backup-$STAMP/$backup_name"
    mv "$dst" "$HOME/.agents-backup-$STAMP/$backup_name"
  fi
  mkdir -p "$(dirname "$dst")"
  cp -a "$src" "$dst"
  ok "安装: $dst"
}

install_item() {
  install_tree "$SRC_DIR/$1" "$INSTALL_DIR/$1" "$1"
}

install_repo_skills() {
  local src name
  [ -d "$SRC_DIR/skills" ] || return 0
  mkdir -p "$INSTALL_DIR/skills"
  for src in "$SRC_DIR/skills"/*/; do
    [ -d "$src" ] || continue
    name="$(basename "$src")"
    install_tree "$src" "$INSTALL_DIR/skills/$name" "skill-$name"
  done
}

install_payload() {
  if [ "$SRC_DIR" = "$INSTALL_DIR" ]; then
    return 0
  fi
  mkdir -p "$INSTALL_DIR"
  local name
  for name in AGENTS.md README.md install.sh engineering; do
    install_item "$name"
  done
  install_repo_skills
}

## 工具检测与安装

ensure_rg() {
  if command -v rg >/dev/null 2>&1; then
    return 0
  fi
  info "安装 ripgrep"
  if command -v apt >/dev/null 2>&1; then
    sudo apt install -y ripgrep
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y ripgrep
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm ripgrep
  elif command -v brew >/dev/null 2>&1; then
    brew install ripgrep
  else
    die "无法自动安装 ripgrep。请手动安装后重试。"
  fi
}

ensure_skill() {
  local source="$1" name="$2"
  if ! command -v npx >/dev/null 2>&1; then
    warn "安装 $name 需要 Node.js 和 npx。"
    return 1
  fi
  info "安装或更新技能: $name"
  npx --yes skills add "$source" \
    --skill "$name" \
    --global \
    --agent codex \
    --agent claude-code \
    --yes
}

graphify_python() {
  local py
  if command -v uv >/dev/null 2>&1; then
    py="$(uv tool dir)/graphifyy/bin/python"
    if [ -x "$py" ]; then
      printf '%s\n' "$py"
      return 0
    fi
  fi
  py="$HOME/.local/pipx/venvs/graphifyy/bin/python"
  if [ -x "$py" ]; then
    printf '%s\n' "$py"
    return 0
  fi
  return 1
}

ensure_graphify() {
  local py
  info "安装或更新 Graphify"
  if command -v uv >/dev/null 2>&1; then
    uv tool install --upgrade 'graphifyy[mcp]' || return 1
  elif command -v pipx >/dev/null 2>&1; then
    pipx install --force 'graphifyy[mcp]' || return 1
  else
    warn "需要 uv 或 pipx 才能安装 Graphify。"
    return 1
  fi
  py="$(graphify_python)" || return 1
  "$py" -c "import graphify, mcp" >/dev/null 2>&1
}

## MCP 注册

ensure_mcp() {
  local name="$1"
  shift
  if ! command -v codex >/dev/null 2>&1; then
    warn "需要 codex 才能注册 Graphify MCP。"
    return 1
  fi
  if codex mcp get "$name" >/dev/null 2>&1; then
    return 0
  fi
  info "注册 MCP 服务: $name"
  codex mcp add "$name" -- "$@"
}

## 全局指令链接

link_agents() {
  local target="$1"
  local dir
  dir="$(dirname "$target")"
  mkdir -p "$dir"

  if [ -L "$target" ] && [ "$(readlink -f "$target" 2>/dev/null)" = "$(readlink -f "$AGENTS_SRC")" ]; then
    return 0
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    warn "保留原文件: $target -> $target.bak-$STAMP"
    mv "$target" "$target.bak-$STAMP"
  fi
  ln -s "$AGENTS_SRC" "$target"
  ok "链接: $target -> $AGENTS_SRC"
}

## 资源链接：rules 与 skills 统一指向 ~/.agents

link_rules() {
  local target="$HOME/.codex/rules"
  if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$INSTALL_DIR")" ]; then
    return 0
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$HOME/.agents-backup-$STAMP"
    warn "保留原目录: $target -> $HOME/.agents-backup-$STAMP/codex-rules"
    mv "$target" "$HOME/.agents-backup-$STAMP/codex-rules"
  fi
  ln -s "$INSTALL_DIR" "$target"
  ok "链接: $target -> $INSTALL_DIR"
}

latest_sha() {
  local repo="$1" sha
  command -v git >/dev/null 2>&1 || {
    warn "需要 git 才能安装上游技能。"
    return 1
  }
  sha="$(GIT_TERMINAL_PROMPT=0 git ls-remote "https://github.com/${repo}.git" HEAD | awk 'NR==1 { print $1 }')"
  [ -n "$sha" ] || return 1
  printf '%s\n' "$sha"
}

fetch_latest() {
  local repo="$1" dest="$2"
  rm -rf "$dest"
  GIT_TERMINAL_PROMPT=0 git clone --depth 1 "https://github.com/${repo}.git" "$dest"
}

sync_upstream_skill() {
  local src="$1" pin="$2"
  local name dst marker
  name="$(basename "$src")"
  dst="$INSTALL_DIR/skills/$name"
  marker="$dst/.myagents-upstream"
  if [ -f "$marker" ] && [ "$(cat "$marker")" = "$pin" ] && [ -f "$dst/SKILL.md" ]; then
    return 0
  fi
  if [ -e "$dst" ] && [ ! -f "$marker" ]; then
    warn "技能已存在且不是本脚本安装的，跳过: $name"
    return 0
  fi
  if [ -e "$dst" ]; then
    mkdir -p "$HOME/.agents-backup-$STAMP"
    warn "保留原技能: $dst -> $HOME/.agents-backup-$STAMP/skill-$name"
    mv "$dst" "$HOME/.agents-backup-$STAMP/skill-$name"
  fi
  mkdir -p "$INSTALL_DIR/skills"
  cp -a "$src" "$dst"
  printf '%s\n' "$pin" > "$marker"
  ok "技能: $name"
}

install_skill_dirs() {
  local pin="$1"
  shift
  local skill
  for skill in "$@"; do
    [ -f "$skill" ] || continue
    sync_upstream_skill "$(dirname "$skill")" "$pin"
  done
}

install_latest_repo_skills() {
  local repo="$1" pinfile="$2"
  shift 2
  local sha tmp actual group spec
  sha="$(latest_sha "$repo")" || return 1
  if [ -f "$pinfile" ] && [ "$(cat "$pinfile")" = "$sha" ]; then
    return 0
  fi
  tmp="$(mktemp -d)"
  fetch_latest "$repo" "$tmp/src" || { rm -rf "$tmp"; return 1; }
  actual="$(git -C "$tmp/src" rev-parse HEAD)"
  for spec in "$@"; do
    install_skill_dirs "$actual" "$tmp/src"/$spec || { rm -rf "$tmp"; return 1; }
  done
  mkdir -p "$(dirname "$pinfile")"
  printf '%s\n' "$actual" > "$pinfile"
  rm -rf "$tmp"
}

install_ponytail_skills() {
  install_latest_repo_skills "$PONYTAIL_REPO" "$INSTALL_DIR/.upstream/ponytail.sha" 'skills/*/SKILL.md'
}

install_matt_skills() {
  install_latest_repo_skills "$MATT_REPO" "$INSTALL_DIR/.upstream/matt-pocock-skills.sha" \
    'skills/engineering/*/SKILL.md' 'skills/productivity/*/SKILL.md'
}

install_graphify_skill() {
  local py src version dst marker pin
  py="$(graphify_python)" || return 1
  src="$("$py" -c 'import graphify, pathlib; print(pathlib.Path(graphify.__file__).parent / "skill.md")')"
  [ -f "$src" ] || return 1
  version="$("$py" -c 'import importlib.metadata as m; print(m.version("graphifyy"))')"
  pin="graphifyy@$version"
  dst="$INSTALL_DIR/skills/graphify"
  marker="$dst/.myagents-upstream"
  if [ -f "$marker" ] && [ "$(cat "$marker")" = "$pin" ] && [ -f "$dst/SKILL.md" ]; then
    return 0
  fi
  if [ -e "$dst" ] && [ ! -f "$marker" ]; then
    warn "技能已存在且不是本脚本安装的，跳过: graphify"
    return 0
  fi
  if [ -e "$dst" ]; then
    mkdir -p "$HOME/.agents-backup-$STAMP"
    warn "保留原技能: $dst -> $HOME/.agents-backup-$STAMP/skill-graphify"
    mv "$dst" "$HOME/.agents-backup-$STAMP/skill-graphify"
  fi
  mkdir -p "$dst"
  cp "$src" "$dst/SKILL.md"
  printf '%s\n' "$pin" > "$marker"
  ok "技能: graphify"
}

link_skill() {
  local src="$1" target="$2" name
  name="$(basename "$src")"
  mkdir -p "$(dirname "$target")"
  if [ -L "$target" ]; then
    if [ "$(readlink -f "$target")" = "$(readlink -f "$src")" ]; then
      return 0
    fi
    rm "$target"
  elif [ -e "$target" ]; then
    if diff -rq "$target" "$src" >/dev/null 2>&1; then
      mkdir -p "$HOME/.agents-backup-$STAMP"
      mv "$target" "$HOME/.agents-backup-$STAMP/skill-$name"
    else
      warn "内容不一致，跳过: $target"
      return 1
    fi
  fi
  ln -s "$src" "$target"
  ok "链接: $target -> $src"
}

link_skills() {
  local src name tool
  [ -d "$INSTALL_DIR/skills" ] || return 0
  shopt -s nullglob
  for src in "$INSTALL_DIR/skills"/*/; do
    src="${src%/}"
    name="$(basename "$src")"
    for tool in claude codex; do
      attempt "skill $name ($tool)" link_skill "$src" "$HOME/.$tool/skills/$name"
    done
  done
  shopt -u nullglob
}

info "安装规则内容"
attempt "规则内容" install_payload
[[ -f "$AGENTS_SRC" ]] || die "规则未安装成功: $AGENTS_SRC"

info "检查工具"
attempt ripgrep ensure_rg
attempt graphify ensure_graphify

info "安装或更新写作技能"
attempt "simple-english" ensure_skill AminBlg/SimpleEnglish simple-english
attempt "tech-doc-style-chinese" ensure_skill Fenng/Tech-Doc-Style-Chinese tech-doc-style-chinese
attempt "ste" ensure_skill dualface/ste-zh ste

info "检查 MCP 服务"
if py="$(graphify_python 2>/dev/null)"; then
  attempt "MCP graphify" ensure_mcp graphify "$py" -m graphify.serve
fi

info "检查全局指令"
link_agents "$HOME/.codex/AGENTS.md"
link_agents "$HOME/.claude/CLAUDE.md"
# fx 的全局指令在 ~/.fx/AGENTS.md。仅在 fx 已安装或已有 ~/.fx 时接入。
if command -v fx >/dev/null 2>&1 || [ -d "$HOME/.fx" ]; then
  link_agents "$HOME/.fx/AGENTS.md"
fi

info "检查上游技能"
attempt ponytail install_ponytail_skills
attempt "matt pocock skills" install_matt_skills
attempt "graphify skill" install_graphify_skill

info "检查资源链接"
attempt "codex rules" link_rules
link_skills

cat <<'EOF'

本包只注册 Graphify MCP。不注册 fff、codegraph、codebase-memory-mcp。
若本机仍有旧服务，请手动执行：
  codex mcp remove fff
  codex mcp remove codegraph
  codex mcp remove codebase-memory-mcp

写作技能由 skills CLI 安装或更新。若操作失败，请检查 Node.js、npx 和网络后重试。
EOF

if [ "${#FAILED[@]}" -gt 0 ]; then
  warn "以下项目未完成:"
  printf '  - %s\n' "${FAILED[@]}"
  warn "规则链接已建立。补装后重新运行本脚本即可。"
  exit 1
fi

ok "完成。重启 Codex 会话后生效。"
