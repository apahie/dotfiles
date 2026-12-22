# CLAUDE.md

## プロジェクト概要

dotfiles管理リポジトリ。`setup.sh` で環境構築を一括実行する。

## 基本方針

- **シンプルな構成・処理を優先する。** 過度な抽象化やカスタム関数を避け、最小限の実装で済ませる。
- 変更を加える前に、各設定が何をするか説明してから適用する。
- 設定の追加提案は控えめに。ユーザーが聞いたときだけ提案する。

## コーディングスタイル

- setup.sh はべき等性（何度実行しても安全）を保つ。
- シンボリックリンクはファイル単位よりディレクトリ単位を優先する。
- 改行コードは LF に統一する（Windows用 .ps1 ファイルを除く）。

## コミット

- コミットメッセージは日本語で記述する。
- 変更単位は小さく、こまめにコミットする。
- 変更を反映するたびにコミットしてよい（指示不要）。コミット後はpushしてよい。

## CLAUDE.md の運用

- 作業中に判明したルールや方針は、必要に応じてこのファイルに自動反映する。

## 技術スタック

- シェル: fish
- ツール管理: mise
- プロンプト: starship（config.fish で常に最後に設定）
- エディタ: neovim
- AI: Claude Code

## 運用方針 (single repo / overlay base)

このリポジトリは **単体で完結し、独立して動く** dotfiles。
職場用 dotfiles ([nagano-hirofumi-16/dotfiles](https://github.com/nagano-hirofumi-16/dotfiles)) からは submodule として参照されるが、依存は **一方向** （こちらから職場側を意識しない）。

### 設計原則

- どんな環境でも `bash setup.sh` 一発で動作することを最優先。
- 職場固有の値（Oracle, OCI, work-vault 等）は持たない。
- 可変な部分は **環境変数で上書き可能** にする（overlay 側からの拡張ポイント）。
  - 例: `auto-report.sh` の `VAULT_NAME=${VAULT_NAME:-my-vault}`

### overlay 拡張ポイント（変更時は work overlay 側に影響することを意識する）

- `~/.apm/apm.yml` は setup.sh がこのリポジトリの `.apm/apm.yml` へ張る symlink だが、overlay 側が自分の manifest へ張り替えることがある。その場合このリポジトリの manifest は install されないため、overlay 側は必要な依存を自分の manifest に持つ。
- fish の `conf.d/` と `fish_function_path` は overlay 側から追加される。
- tmux は `.tmux.conf` の末尾で `~/.tmux.local.conf` を読む（無ければ何もしない）。overlay 側はそこに追加の設定や hook を置く。`after-new-session` の hook は base が concierge の起動に使っており、overlay 側が `set-hook -g` で置くと置き換わる。
- Claude Code の `settings.json`（base）は overlay 側が overlay 断片とマージし実体 `~/.claude/settings.json` を生成する（ユーザーレベルの `settings.local.json` は Claude Code に読み込まれないため）。
- `~/.claude/agents/`, `~/.claude/skills/` は overlay 側が同名衝突しない範囲で追加する。
- mise の `MISE_ENV` で `config.<env>.toml` が overlay 側から merge 読み込みされる。
- fish 関数 `concierge` が読むコンシェルジュの指示 `~/.claude/concierge-prompt.md` は、setup.sh がこのリポジトリの `.claude-linux/concierge-prompt.md` へ張る symlink だが、overlay 側が自分の指示へ張り替えることがある。指示は overlay 側と独立に管理し、共通部分の修正は互いに反映されない。起動場所の vault は `VAULT_NAME` で切り替わる。関数は起動中、右半分に `~/.local/state/concierge/status.md` を表示するペインを開き、終わると閉じる。表示は関数 `concierge-status` が受け持ち、Markdown のリンクを OSC 8 のリンクにして文字だけを出す。`.tmux.conf` で `terminal-features` に `hyperlinks` を足しているのは、このリンクを外の端末へ渡すため。中身はセッションが指示に従って書くので、overlay 側の指示にも「状況の表示」の節が要る。
