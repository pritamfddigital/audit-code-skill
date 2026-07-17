#!/usr/bin/env bash
# audit-code skill installer — macOS / Linux (and Windows via Git Bash/WSL)
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/pritamfddigital/audit-code-skill/main/install.sh | bash
#   ./install.sh                 # auto-detect installed agents
#   ./install.sh --claude        # Claude Code only
#   ./install.sh --codex         # Codex CLI only
#   ./install.sh --agents        # generic ~/.agents/skills location
#   ./install.sh --all           # all of the above
set -euo pipefail

SKILL_NAME="audit-code"
SKILL_FILES=("SKILL.md" "checklists.md" "report-template.md")
RAW_BASE="${AUDIT_CODE_RAW_BASE:-https://raw.githubusercontent.com/pritamfddigital/audit-code-skill/main}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd || echo "")"

log()  { printf '\033[1;32m[audit-code]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[audit-code]\033[0m %s\n' "$*" >&2; }

# --- resolve which agents to install for -------------------------------------
WANT_CLAUDE=false
WANT_CODEX=false
WANT_AGENTS=false
EXPLICIT=false

for arg in "$@"; do
  case "$arg" in
    --claude) WANT_CLAUDE=true; EXPLICIT=true ;;
    --codex)  WANT_CODEX=true;  EXPLICIT=true ;;
    --agents) WANT_AGENTS=true; EXPLICIT=true ;;
    --all)    WANT_CLAUDE=true; WANT_CODEX=true; WANT_AGENTS=true; EXPLICIT=true ;;
    -h|--help)
      sed -n '2,12p' "$0" 2>/dev/null || true
      exit 0 ;;
    *) err "Unknown option: $arg (use --claude, --codex, --agents, --all)"; exit 1 ;;
  esac
done

if [ "$EXPLICIT" = false ]; then
  # Auto-detect: install for every agent that already has a home dir.
  [ -d "$HOME/.claude" ] && WANT_CLAUDE=true
  [ -d "$HOME/.codex" ]  && WANT_CODEX=true
  [ -d "$HOME/.agents" ] && WANT_AGENTS=true
  if [ "$WANT_CLAUDE" = false ] && [ "$WANT_CODEX" = false ] && [ "$WANT_AGENTS" = false ]; then
    log "No agent directories found — defaulting to Claude Code (~/.claude/skills)."
    WANT_CLAUDE=true
  fi
fi

TARGETS=()
[ "$WANT_CLAUDE" = true ] && TARGETS+=("$HOME/.claude/skills/$SKILL_NAME")
[ "$WANT_CODEX" = true ]  && TARGETS+=("$HOME/.codex/skills/$SKILL_NAME")
[ "$WANT_AGENTS" = true ] && TARGETS+=("$HOME/.agents/skills/$SKILL_NAME")

# --- get the skill files (local repo copy, else download) ---------------------
SRC_DIR=""
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/skills/$SKILL_NAME/SKILL.md" ]; then
  SRC_DIR="$SCRIPT_DIR/skills/$SKILL_NAME"
  log "Installing from local checkout: $SRC_DIR"
else
  SRC_DIR="$(mktemp -d)"
  trap 'rm -rf "$SRC_DIR"' EXIT
  log "Downloading skill files from $RAW_BASE ..."
  for f in "${SKILL_FILES[@]}"; do
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL "$RAW_BASE/skills/$SKILL_NAME/$f" -o "$SRC_DIR/$f"
    elif command -v wget >/dev/null 2>&1; then
      wget -q "$RAW_BASE/skills/$SKILL_NAME/$f" -O "$SRC_DIR/$f"
    else
      err "Neither curl nor wget found. Install one, or clone the repo and run ./install.sh"
      exit 1
    fi
  done
fi

for f in "${SKILL_FILES[@]}"; do
  if [ ! -s "$SRC_DIR/$f" ]; then
    err "Missing or empty skill file: $f — aborting."
    exit 1
  fi
done

# --- install ------------------------------------------------------------------
for target in "${TARGETS[@]}"; do
  mkdir -p "$target"
  for f in "${SKILL_FILES[@]}"; do
    cp "$SRC_DIR/$f" "$target/$f"
  done
  log "Installed → $target"
done

log "Done. Invoke with /audit-code (Claude Code) or \$audit-code (Codex CLI)."
