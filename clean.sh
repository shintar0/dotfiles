#!/usr/bin/env bash
# install.sh が張った symlink を削除する。
# リポジトリ外を指しているリンクは消さない。
#
# 使い方:
#   ./clean.sh --dry-run   削除対象を表示
#   ./clean.sh             削除する
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

targets=(
	"$HOME/.zshrc"
	"$HOME/.gitconfig"
	"$HOME/.claude/CLAUDE.md"
	"$HOME/.config/bat/config"
	"$HOME/.config/nvim/init.lua"
	"$HOME/.config/Code/User/settings.json"
	"$HOME/.config/ghostty/config.ghostty"
	"$HOME/.config/starship.toml"
	"$HOME/.config/opencode/AGENTS.md"
	"$HOME/.config/opencode/opencode.json"
	"$HOME/.config/opencode/cli.json"
	"$HOME/.config/opencode/tui.json"
)

for target in "${targets[@]}"; do
	if [ ! -L "$target" ]; then
		continue
	fi
	dest="$(readlink "$target")"
	case "$dest" in
	"$DOTFILES_DIR"/*)
		if [ "$DRY_RUN" -eq 1 ]; then
			echo "[dry-run] rm $target"
		else
			rm "$target"
			echo "[INFO] 削除: $target"
		fi
		;;
	*)
		echo "[INFO] スキップ（dotfiles 外を指している）: $target → $dest"
		;;
	esac
done
