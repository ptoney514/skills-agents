#!/bin/bash
# Sync Skills Script
# Symlinks the skills in this workspace into each agent harness.
#
#   Claude Code   ~/.claude/skills          every skill
#   Codex         ~/.codex/skills           skills listed in shared-skills.txt
#   Antigravity   ~/.gemini/config/skills   skills listed in shared-skills.txt
#
# T3 Code runs these harnesses, so it picks the skills up from them.
# A target that exists and is not a symlink is never replaced.

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKSPACE_DIR="$(dirname "$SCRIPT_DIR")"
SKILLS_DIR="$WORKSPACE_DIR/skills"
SHARED_LIST="$SCRIPT_DIR/shared-skills.txt"

is_shared() {
    [ -f "$SHARED_LIST" ] && grep -v '^[[:space:]]*#' "$SHARED_LIST" | grep -qx "$1"
}

link_skill() { # skill_path target_dir
    local skill_name link_path
    skill_name=$(basename "$1")
    link_path="$2/$skill_name"
    if [ -L "$link_path" ]; then
        rm "$link_path"
    elif [ -e "$link_path" ]; then
        echo "   ⚠️  $skill_name exists in $2 and is not a symlink; left alone"
        return 1
    fi
    ln -s "$1" "$link_path"
}

sync_target() { # label target_dir all|shared
    local label="$1" target="$2" mode="$3" count=0
    echo "🔄 $label: $target"
    mkdir -p "$target"
    for skill_path in "$SKILLS_DIR"/*; do
        [ -d "$skill_path" ] && [ -f "$skill_path/SKILL.md" ] || continue
        if [ "$mode" = "shared" ] && ! is_shared "$(basename "$skill_path")"; then
            continue
        fi
        if link_skill "$skill_path" "$target"; then
            count=$((count + 1))
        fi
    done
    echo "   ✅ $count skill(s) linked"
    echo ""
}

sync_target "Claude Code" "$HOME/.claude/skills" all
sync_target "Codex" "$HOME/.codex/skills" shared
sync_target "Antigravity" "$HOME/.gemini/config/skills" shared
