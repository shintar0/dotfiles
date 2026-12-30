# dotfiles

Ubuntu（自宅サーバ / デスクトップ）向けの最小構成の設定。

## 含むもの

| 項目 | 内容 |
|---|---|
| シェル | zsh（履歴・補完・eza/bat/fzf・プラグイン） |
| プロンプト | starship（Gruvbox Rainbow） |
| AI / エディタ | OpenCode（`AGENTS.md` / 設定 / キーバインド） |
| エディタ | Neovim / VSCode の設定 |
| 端末 | Ghostty の設定 |
| Git | `.gitconfig`（delta 連携） |
| フォント | UDEV Gothic（install.sh が導入） |
| ツール管理 | mise（`config.toml`：node / bun / wrangler / starship / OpenCode、24h 待機） |
| デスクトップ | KasmVNC / XFCE（`xstartup`・`kasmvnc.yaml`）、fcitx5 自動起動、既定アプリ（`mimeapps.list`） |
| 更新 | apt の自動更新を有効化 |

## 使い方

```bash
git clone git@github.com:shintar0/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run   # 変更内容の確認
./install.sh             # 適用
```

何度実行しても同じ状態になる（冪等）。既存の設定ファイルは
`<ファイル>.bak.<日時>` に退避してから symlink を張る。

## install.sh がやること

1. `packages/apt_common.txt` の不足パッケージを apt で導入
2. zsh プラグインを `~/.local/share/zsh/plugins` に clone
3. mise を導入（Ubuntu 26.04+ は `ppa:jdxcode/mise`、それ以外は `mise.jdx.dev/deb`）し、`config.toml` を信頼してツール（starship / OpenCode / node / bun / wrangler）を導入。Google Chrome も未導入なら導入
4. UDEV Gothic を `~/.local/share/fonts` に導入
5. apt の自動更新を有効化
6. 設定ファイルの symlink を作成
7. `zsh/env.zsh` を example から作成し、デフォルトシェルを zsh に

## symlink 一覧

| リポジトリ | リンク先 |
|---|---|
| `.zshrc` | `~/.zshrc` |
| `.gitconfig` | `~/.gitconfig` |
| `.claude/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `.config/bat/config` | `~/.config/bat/config` |
| `.config/nvim/init.lua` | `~/.config/nvim/init.lua` |
| `.config/Code/User/settings.json` | `~/.config/Code/User/settings.json` |
| `.config/ghostty/config.ghostty` | `~/.config/ghostty/config.ghostty` |
| `.config/starship.toml` | `~/.config/starship.toml` |
| `.config/opencode/AGENTS.md` | `~/.config/opencode/AGENTS.md` |
| `.config/opencode/opencode.json` | `~/.config/opencode/opencode.json` |
| `.config/opencode/cli.json` | `~/.config/opencode/cli.json` |
| `.config/opencode/tui.json` | `~/.config/opencode/tui.json` |
| `.config/mise/config.toml` | `~/.config/mise/config.toml` |
| `.config/git/ignore` | `~/.config/git/ignore` |
| `.config/autostart/org.fcitx.Fcitx5.desktop` | `~/.config/autostart/org.fcitx.Fcitx5.desktop` |
| `.config/mimeapps.list` | `~/.config/mimeapps.list` |
| `.vnc/xstartup` | `~/.vnc/xstartup` |
| `.vnc/kasmvnc.yaml` | `~/.vnc/kasmvnc.yaml` |

## 環境変数

`zsh/env.zsh`（git 管理外、example から作成）にマシン固有の設定を書く。

```zsh
export DOTFILES_HOST=true   # starship などホスト向け設定を有効化
```

## 秘密情報

* `.config/opencode/service.json` は端末ごとのパスワードを含むため **git 管理外**
* `.git-credentials` も管理外
* `~/.vnc/passwd`（KasmVNC のパスワード）も管理外
* dotfiles に秘密情報を置かない

## アンインストール

```bash
./clean.sh --dry-run
./clean.sh
```

dotfiles を指している symlink だけを削除する（実体ファイルは残す）。

## License

[LICENSE.md](LICENSE.md) / [LICENSE.ja.md](LICENSE.ja.md)
