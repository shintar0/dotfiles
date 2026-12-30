#!/usr/bin/env bash
# dotfiles セットアップ。何度実行しても同じ状態になる（冪等）。
#
# 使い方:
#   ./install.sh --dry-run   変更内容を表示するだけ
#   ./install.sh             適用する
#
# 入れるもの:
#   mise / apt パッケージ（packages/apt_common.txt）/ zsh プラグイン / starship
#   Google Chrome / OpenCode / UDEV Gothic / apt 自動更新 / 各設定の symlink
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

log() { printf '%s\n' "$*"; }
run() {
	if [ "$DRY_RUN" -eq 1 ]; then
		log "[dry-run] $*"
	else
		"$@"
	fi
}

# ============================
# 1. apt パッケージ
# ============================
install_packages() {
	local missing=()
	local pkg
	while IFS= read -r pkg || [ -n "$pkg" ]; do
		[[ -z "$pkg" || "$pkg" =~ ^# ]] && continue
		dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
	done <"$DOTFILES_DIR/packages/apt_common.txt"

	if [ ${#missing[@]} -eq 0 ]; then
		log "[INFO] apt: すべて導入済み"
		return
	fi
	log "[INFO] apt install: ${missing[*]}"
	run sudo apt-get update -qq
	run sudo apt-get install -y "${missing[@]}"
}

# ============================
# 2. zsh プラグイン
# ============================
install_zsh_plugins() {
	local plugin_dir="${HOME}/.local/share/zsh/plugins"
	run mkdir -p "$plugin_dir"

	local plugins=(
		"https://github.com/zsh-users/zsh-autosuggestions"
		"https://github.com/zsh-users/zsh-syntax-highlighting"
		"https://github.com/olets/zsh-abbr"
	)
	local repo name
	for repo in "${plugins[@]}"; do
		name="${repo##*/}"
		if [ -d "${plugin_dir}/${name}" ]; then
			log "[INFO] プラグイン: ${name} は導入済み"
			continue
		fi
		log "[INFO] プラグインを導入: ${name}"
		run git clone --depth=1 "$repo" "${plugin_dir}/${name}"
	done

	if [ -f "${plugin_dir}/zsh-abbr/.gitmodules" ] && [ -z "$(ls -A "${plugin_dir}/zsh-abbr/zsh-job-queue" 2>/dev/null)" ]; then
		run git -C "${plugin_dir}/zsh-abbr" submodule update --init
	fi
}


# ============================
# 3. mise（starship / OpenCode などの管理）
# ============================
install_mise() {
	if command -v mise >/dev/null 2>&1; then
		log "[INFO] mise: 導入済み"
		return
	fi
	local version_id
	version_id="$(. /etc/os-release 2>/dev/null; printf '%s' "${VERSION_ID:-}")"
	if dpkg --compare-versions "${version_id:-0}" ge "26.04"; then
		log "[INFO] mise を導入（PPA: ppa:jdxcode/mise）"
		if [ "$DRY_RUN" -eq 1 ]; then
			log "[dry-run] ppa:jdxcode/mise を追加して mise を導入"
			return
		fi
		sudo apt-get update -qq
		sudo apt-get install -y software-properties-common
		sudo add-apt-repository -y ppa:jdxcode/mise
		sudo apt-get update -qq
		sudo apt-get install -y mise
		return
	fi
	log "[INFO] mise を導入（apt リポジトリ）"
	if [ "$DRY_RUN" -eq 1 ]; then
		log "[dry-run] mise の apt リポジトリを追加して mise を導入"
		return
	fi
	sudo apt-get update -qq
	sudo apt-get install -y curl gpg
	sudo install -dm 755 /etc/apt/keyrings
	curl -fsSL https://mise.jdx.dev/gpg-key.pub |
		gpg --dearmor |
		sudo tee /etc/apt/keyrings/mise-archive-keyring.gpg >/dev/null
	sudo chmod 644 /etc/apt/keyrings/mise-archive-keyring.gpg
	echo "deb [signed-by=/etc/apt/keyrings/mise-archive-keyring.gpg arch=amd64,arm64] https://mise.jdx.dev/deb stable main" |
		sudo tee /etc/apt/sources.list.d/mise.list >/dev/null
	sudo chmod 644 /etc/apt/sources.list.d/mise.list
	sudo apt-get update -qq
	sudo apt-get install -y mise
}

# ============================
# 4. ツール（未導入のものだけ）
# ============================
install_eza() {
	if command -v eza >/dev/null 2>&1; then
		log "[INFO] eza: 導入済み"
		return
	fi
	log "[INFO] eza を導入（公式リポジトリ）"
	if [ "$DRY_RUN" -eq 1 ]; then
		log "[dry-run] eza の apt リポジトリを追加して導入"
		return
	fi
	sudo mkdir -p /etc/apt/keyrings
	wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc |
		sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg
	echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" |
		sudo tee /etc/apt/sources.list.d/gierens.list >/dev/null
	sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
	sudo apt-get update -qq
	sudo apt-get install -y eza
}

install_starship() {
	if ! command -v mise >/dev/null 2>&1; then
		log "[WARN] mise が見つかりません。starship は mise 経由で導入するためスキップ"
		return
	fi
	if mise which starship >/dev/null 2>&1; then
		log "[INFO] starship: 導入済み (mise)"
		return
	fi
	if command -v starship >/dev/null 2>&1; then
		log "[WARN] mise 管理外の starship が見つかります: $(command -v starship)（移行するには手動バイナリを削除）"
	fi
	log "[INFO] starship を導入 (mise)"
	run mise use -g starship@latest
}

install_chrome() {
	if command -v google-chrome >/dev/null 2>&1; then
		log "[INFO] Google Chrome: 導入済み"
		return
	fi
	log "[INFO] Google Chrome を導入"
	local deb="/tmp/google-chrome-stable_current_amd64.deb"
	run curl -fsSL -o "$deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
	run sudo apt-get install -y "$deb"
	run rm -f "$deb"
}

install_opencode() {
	if ! command -v mise >/dev/null 2>&1; then
		log "[WARN] mise が見つかりません。OpenCode は mise 経由で導入するためスキップ"
		return
	fi
	if mise which opencode >/dev/null 2>&1; then
		log "[INFO] OpenCode: 導入済み (mise)"
		return
	fi
	log "[INFO] OpenCode を導入 (mise)"
	run mise use -g opencode@latest
}

install_font() {
	local font_dir="${HOME}/.local/share/fonts"
	local installed_fonts
	installed_fonts="$(fc-list 2>/dev/null || true)"
	if grep -qi "udev gothic" <<<"$installed_fonts"; then
		log "[INFO] UDEV Gothic: 導入済み"
		return
	fi
	log "[INFO] UDEV Gothic を導入"
	if [ "$DRY_RUN" -eq 1 ]; then
		log "[dry-run] UDEV Gothic を GitHub Releases から ${font_dir} へ導入"
		return
	fi
	local url
	url="$(curl -fsSL https://api.github.com/repos/yuru7/udev-gothic/releases/latest |
		grep -oP '"browser_download_url":\s*"\K[^"]+UDEVGothic_NF[^"]+\.zip' | head -1)"
	if [ -z "$url" ]; then
		log "[ERROR] UDEV Gothic のダウンロード URL を取得できませんでした"
		return 1
	fi
	local tmp="/tmp/udev-gothic"
	run mkdir -p "$font_dir" "$tmp"
	run curl -fsSL -o "$tmp/font.zip" "$url"
	run unzip -oq "$tmp/font.zip" -d "$tmp"
	if [ "$DRY_RUN" -eq 0 ]; then
		find "$tmp" -name "*.ttf" -exec cp {} "$font_dir/" \;
		fc-cache -f >/dev/null
	fi
	run rm -rf "$tmp"
}

# ============================
# 4. apt 自動更新
# ============================
enable_unattended_upgrades() {
	local conf="/etc/apt/apt.conf.d/20auto-upgrades"
	if grep -q 'Unattended-Upgrade "1"' "$conf" 2>/dev/null; then
		log "[INFO] apt 自動更新: 有効"
		return
	fi
	log "[INFO] apt 自動更新を有効化"
	if [ "$DRY_RUN" -eq 1 ]; then
		log "[dry-run] 20auto-upgrades を書き込む"
		return
	fi
	printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' |
		sudo tee "$conf" >/dev/null
}

# ============================
# 5. symlink
# ============================
symlinks=(
	".zshrc:$HOME/.zshrc"
	".gitconfig:$HOME/.gitconfig"
	".claude/CLAUDE.md:$HOME/.claude/CLAUDE.md"
	".config/bat/config:$HOME/.config/bat/config"
	".config/nvim/init.lua:$HOME/.config/nvim/init.lua"
	".config/Code/User/settings.json:$HOME/.config/Code/User/settings.json"
	".config/ghostty/config.ghostty:$HOME/.config/ghostty/config.ghostty"
	".config/starship.toml:$HOME/.config/starship.toml"
	".config/opencode/AGENTS.md:$HOME/.config/opencode/AGENTS.md"
	".config/opencode/opencode.json:$HOME/.config/opencode/opencode.json"
	".config/opencode/cli.json:$HOME/.config/opencode/cli.json"
	".config/opencode/tui.json:$HOME/.config/opencode/tui.json"
	".config/mise/config.toml:$HOME/.config/mise/config.toml"
	".config/git/ignore:$HOME/.config/git/ignore"
	".config/autostart/org.fcitx.Fcitx5.desktop:$HOME/.config/autostart/org.fcitx.Fcitx5.desktop"
	".config/mimeapps.list:$HOME/.config/mimeapps.list"
	".vnc/xstartup:$HOME/.vnc/xstartup"
	".vnc/kasmvnc.yaml:$HOME/.vnc/kasmvnc.yaml"
)

create_symlinks() {
	local entry source dest
	for entry in "${symlinks[@]}"; do
		IFS=":" read -r source dest <<<"$entry"
		source="${DOTFILES_DIR}/${source}"
		run mkdir -p "$(dirname "$dest")"

		if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$source" ]; then
			log "[INFO] リンク済み: $dest"
			continue
		fi

		# 既存の実ファイルはタイムスタンプ付きで退避する
		if [ -e "$dest" ] && [ ! -L "$dest" ]; then
			local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
			log "[INFO] 退避: $dest → $backup"
			run mv "$dest" "$backup"
		fi

		log "[INFO] リンク: $dest → $source"
		run ln -sfn "$source" "$dest"
	done
}

# ============================
# 6. シェル / 環境変数
# ============================
setup_shell() {
	if [ ! -f "${DOTFILES_DIR}/zsh/env.zsh" ]; then
		log "[INFO] zsh/env.zsh を example から作成"
		run cp "${DOTFILES_DIR}/zsh/env.zsh.example" "${DOTFILES_DIR}/zsh/env.zsh"
	fi

	local zsh_path
	zsh_path="$(command -v zsh || true)"
	if [ -z "$zsh_path" ]; then
		log "[WARN] zsh が見つかりません"
		return
	fi
	local user_name
	user_name="$(id -un)"
	if [ "${SHELL:-}" = "$zsh_path" ]; then
		log "[INFO] デフォルトシェル: zsh"
		return
	fi
	log "[INFO] デフォルトシェルを zsh に変更"
	run sudo chsh -s "$zsh_path" "$user_name"
}

# ============================
# main
# ============================
main() {
	log "dotfiles: ${DOTFILES_DIR}"
	[ "$DRY_RUN" -eq 1 ] && log "（dry-run: 変更しません）"

	install_mise
	if command -v mise >/dev/null 2>&1 && [ -f "${DOTFILES_DIR}/.config/mise/config.toml" ]; then
		log "[INFO] mise: config.toml を信頼"
		run mise trust "${DOTFILES_DIR}/.config/mise/config.toml" || true
	fi
	install_packages
	install_zsh_plugins
	install_eza
	install_starship
	install_chrome
	install_opencode
	install_font
	enable_unattended_upgrades
	create_symlinks
	if command -v mise >/dev/null 2>&1 && [ -f "${DOTFILES_DIR}/.config/mise/config.toml" ]; then
		log "[INFO] mise: config.toml のツールを導入"
		run mise install
	fi
	setup_shell

	log "[INFO] 完了"
}

main
