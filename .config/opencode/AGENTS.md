# マシン共通ルール

## 言語
- 応答・ドキュメント・コミットメッセージは日本語で書く。
- 既存のグローバル規約（`~/.claude/CLAUDE.md`）も合わせて守る。

## 環境
- `~/dotfiles` は現在壊れており、再構築中。設定はグローバル（`~/.config/...`）に直接置く。
- 再構築の計画と現状は SilverBullet の `Dev/Dotfiles` と `Projects/Dotfiles 追加修正` に記録する。

## SilverBullet への記録
MCP サーバー `silverbullet`（スペース `Notes`）を使う。

### タイミング
- 1つの作業・タスクが完了したら、1エントリ記録する。
- 作業の途中経過や軽い調査だけのときは書かない。
- ユーザーが「記録しないで」と言ったら書かない。

### 手順
1. 書き込み前に `help(topic: "Notes Guide")` を読み、構成と命名に従う。
2. 今日の `Journal/YYYY-MM-DD` を `read` し、なければ `write` で作成する。
   - frontmatter: `tags: journal` / `date: "YYYY-MM-DD"`
3. 既存の Journal を読んでから追記し、同じ内容を重複させない。
4. 関連する `Projects/` / `Infra/` / `Dev/` のページも更新する。
5. 既存ページは `read` して `edit`（`ifRevision`）。新規ページは `write`。

### 書く内容
- やったこと
- なぜ（判断理由）
- 結果（確認したこと）
- 次にやること（あれば）
- 関連ページへの `[[...]]` リンク

### 記録先の目安
| 内容 | ページ |
|---|---|
| 日々の作業ログ | `Journal/YYYY-MM-DD` |
| プロジェクトの進捗・決定 | `Projects/<名前>` |
| インフラの変更 | `Infra/Services/<名前>` / `Infra/Runbooks/<名前>` |
| 再利用する知識 | `Dev/<トピック>` |
| 未分類 | `Inbox/Quick Note` |

### 禁止
- パスワード・トークン・個人情報を書かない。
- `Library/` にノートを置かない。
- 既存ページの大量移動・削除は、ユーザーに確認してから行う。

### 注意
- Runtime API が無効なため `lua` / `screenshot` は使えない。`read` / `write` / `edit` / `search` を使う。
- MCP が使えないときは、記録できなかったことを報告する。
