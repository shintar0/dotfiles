# ===== dotfiles のパス（クローン先を変えた場合はここを修正）=====
DOTFILES_DIR="${HOME}/dotfiles"

# ===== 環境変数（マシン固有・git 管理外）=====
if [ -f "${DOTFILES_DIR}/zsh/env.zsh" ]; then
    source "${DOTFILES_DIR}/zsh/env.zsh"
fi

# ===== 共通設定 =====
source "${DOTFILES_DIR}/zsh/common.zsh"

# ===== Starship =====
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# ===== 入力メソッド =====
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx

# ===== 入っている場合だけ使うツール =====
command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
[ -d "${HOME}/.opencode/bin" ] && export PATH="${HOME}/.opencode/bin:${PATH}"
