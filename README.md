# dotfiles

このリポジトリは、macOS・Windows・Linux のユーザー環境を管理する設定集です。
シェル、ターミナル、Neovimなどの設定と、よく使うツール類をまとめています。

設定ファイルはリポジトリからホームディレクトリへリンクします。macOSとLinuxではGNU Stow、WindowsではPowerShellを使います。

## 設計思想

- **設定はすべてコードで管理する**
  - 設定ファイルはリポジトリ内で編集する。
- **設定ファイルはリポジトリから直接リンクする**
  - 初回セットアップ後は、リポジトリ内のファイルを編集すると即時に反映される。
- **パッケージはOS標準の管理ツールを使う**
  - macOSはHomebrew、UbuntuはAPT、Arch Linuxはpacman、WindowsはScoopで管理する。
- **再現性を重視する**
  - macOSのパッケージは `platforms/macos/Brewfile`、Windowsのパッケージは `platforms/windows/scoopfile.json` に固定する。
- **必要なものだけを入れる**
  - 各OSのパッケージファイルに記載したものだけを導入する。

## まず覚えること

1. 設定ファイルはリポジトリ内で編集する。
2. macOSとLinuxの初回セットアップでは、GNU Stowが設定ファイルをホームディレクトリへリンクする。
3. Windowsの初回セットアップでは、PowerShellが設定ファイルをホームディレクトリへリンクする。
4. パッケージを変更したときだけ、使用しているOSの導入スクリプトを再実行する。

## ghqの使い方

リモートリポジトリは `~/ghq` 配下で管理します。ghqはリモートURLに合わせて、`github.com/組織名/リポジトリ名`の形式で配置します。

```bash
ghq get https://github.com/OWNER/REPOSITORY
ghq list
ghq list -p
ghq get -u https://github.com/OWNER/REPOSITORY
```

`fzf`がインストールされている環境では、`fghq`でリポジトリを選んで移動できます。設定を反映するには、bashまたはzshで`source ~/.bashrc`または`source ~/.zshrc`を実行し、PowerShellでは新しいセッションを起動してください。

## OS別のセットアップ

初めて端末を構成するときは、使用するOSのREADMEを上から順に実行してください。各READMEは、Gitがインストールされていない状態から、リポジトリの取得、パッケージの導入、設定ファイルのリンクまでを説明しています。

- [macOS](platforms/macos/README.md)
- [Ubuntu](platforms/ubuntu/README.md)
- [Arch Linux](platforms/arch/README.md)
- [Windows](platforms/windows/README.md)

## 設定変更を端末へ反映する方法

設定ファイルはリポジトリから直接リンクされているため、編集後に適用コマンドを実行する必要はありません。シェルやtmuxを再読み込みします。

- **bash**: `source ~/.bashrc`
- **zsh**: `source ~/.zshrc`
- **tmux**: `tmux source-file ~/.tmux.conf`
- **nvim**: 終了して起動し直す

パッケージを変更した場合は、使用しているOSの導入手順を再実行します。

- **macOS**: `brew bundle --file ./platforms/macos/Brewfile`
- **Ubuntu**: `sh platforms/ubuntu/install.sh`
- **Arch Linux**: `sh platforms/arch/install.sh`
- **Windows**: `.\platforms\windows\install.ps1`

`github-copilot-cli` は現在HomebrewとScoopの公式パッケージに含まれていないため、各マニフェストには含めていません。

## AIエージェント用スキルの導入

スキルの正本はこのリポジトリの `.agents/skills/` に置きます。macOSとLinuxではOS別セットアップから呼び出すGNU Stow適用処理、Windowsでは `platforms/windows/link.ps1` によって、`~/.agents/skills/` から参照できるようにします。リンク先はリポジトリ内なので、変更はリポジトリで管理され、各エージェントからも同じ内容を参照できます。

配布元から新しいスキルを追加する場合は、Node.js 22.20 以降を用意し、リポジトリのルートで Skills CLI を実行します。`-g` は付けずに実行するとプロジェクトに追加されます。

```bash
cd ~/dotfiles
npx skills add <配布元> --skill <スキル名>
```

すでに `npx skills add ... -g` で端末のグローバル領域に追加したスキルを管理する場合は、そのスキルのフォルダー全体を `.agents/skills/<スキル名>/` に移動してください。`SKILL.md` だけでなく `scripts/` や `references/` などの関連ファイルも含めます。移動元がほかのエージェントから参照されている場合があるため、移動前にパスを確認し、以後はリポジトリ側を編集してください。グローバル導入しただけでは、このリポジトリには反映されません。

新しいスキルを追加したら、リンク先が未作成の端末でリンクスクリプトを再実行してください。以前に同じ名前のスキルをグローバル導入している場合、リンク先が競合することがあります。適用前に既存の `~/.agents/skills` を確認し、必要な内容を退避してから実行してください。

登録状況は Skills CLI でも確認できます。

```bash
npx skills list -g
```

このリポジトリで管理するスキルは、グローバルに別途 `npx skills add ... -g` して更新するのではなく、`.agents/skills/` の内容を更新してください。配布元から更新を取り込む場合は、リポジトリ内で Skills CLI を使って更新し、差分を確認してコミットします。

### 管理しているスキル

このリポジトリでは、次のスキルを `.agents/skills/` で管理しています。各スキル名から `SKILL.md` を開くと、詳しい使い方を確認できます。

#### Matt Pocockのスキル

以下は [`mattpocock/skills`](https://github.com/mattpocock/skills) から導入したスキルです。

| スキル | 内容 |
| --- | --- |
| [ask-matt](.agents/skills/ask-matt/SKILL.md) | 目的に合うスキルや作業フローを案内する |
| [chief-of-staff](.agents/skills/chief-of-staff/SKILL.md) | 長期的な目標に向けて複数の作業を調整する |
| [claude-handoff](.agents/skills/claude-handoff/SKILL.md) | 現在の会話を新しいバックグラウンドエージェントに引き継ぐ |
| [code-review](.agents/skills/code-review/SKILL.md) | コーディング規約と仕様の両面から変更をレビューする |
| [codebase-design](.agents/skills/codebase-design/SKILL.md) | モジュールの境界やインターフェースを設計する |
| [diagnosing-bugs](.agents/skills/diagnosing-bugs/SKILL.md) | 難しい不具合や性能低下の原因を調べる |
| [domain-modeling](.agents/skills/domain-modeling/SKILL.md) | 用語集やADRを通じてプロジェクトのドメインモデルを整える |
| [git-guardrails-claude-code](.agents/skills/git-guardrails-claude-code/SKILL.md) | Claude Codeで危険なGit操作を防ぐフックを設定する |
| [grill-me](.agents/skills/grill-me/SKILL.md) | 計画や設計を質問形式で掘り下げる |
| [grill-with-docs](.agents/skills/grill-with-docs/SKILL.md) | 計画や設計を質問で整理し、用語集やADRにも記録する |
| [grilling](.agents/skills/grilling/SKILL.md) | 計画やアイデアを厳しく問い直して検証する |
| [handoff](.agents/skills/handoff/SKILL.md) | 別のエージェントが作業を続けられる引き継ぎ文書を作る |
| [implement](.agents/skills/implement/SKILL.md) | 仕様やチケットに沿って実装する |
| [implement-spec](.agents/skills/implement-spec/SKILL.md) | `to-spec` や `to-tickets` の成果をコードに実装する |
| [improve-codebase-architecture](.agents/skills/improve-codebase-architecture/SKILL.md) | コードベースの設計改善候補を調べ、選んだ案を掘り下げる |
| [loop-me](.agents/skills/loop-me/SKILL.md) | 作りたいワークフローの仕様を質問で整理する |
| [migrate-to-shoehorn](.agents/skills/migrate-to-shoehorn/SKILL.md) | テストの型アサーションをshoehornに置き換える |
| [pr](.agents/skills/pr/SKILL.md) | プルリクエストの説明文を書く |
| [prototype](.agents/skills/prototype/SKILL.md) | 設計上の疑問を確かめる使い捨ての試作品を作る |
| [research](.agents/skills/research/SKILL.md) | 信頼できる一次情報を調べ、結果を文書にまとめる |
| [retro](.agents/skills/retro/SKILL.md) | コーディングセッションを振り返る |
| [scaffold-exercises](.agents/skills/scaffold-exercises/SKILL.md) | 演習問題・解答・解説のディレクトリ構成を作る |
| [setup-matt-pocock-skills](.agents/skills/setup-matt-pocock-skills/SKILL.md) | エンジニアリング用スキルの課題管理や文書構成を設定する |
| [setup-pre-commit](.agents/skills/setup-pre-commit/SKILL.md) | lint、型チェック、テストを実行するpre-commitフックを設定する |
| [setup-ts-deep-modules](.agents/skills/setup-ts-deep-modules/SKILL.md) | TypeScriptプロジェクトでdeep moduleの境界を設定する |
| [tdd](.agents/skills/tdd/SKILL.md) | テストを先に書く手順で機能を実装する |
| [teach](.agents/skills/teach/SKILL.md) | このワークスペースに関する技術や概念を説明する |
| [to-questionnaire](.agents/skills/to-questionnaire/SKILL.md) | 未確定の判断事項を回答用の質問票にする |
| [to-spec](.agents/skills/to-spec/SKILL.md) | 会話の内容を仕様にまとめ、課題管理先に登録する |
| [to-tickets](.agents/skills/to-tickets/SKILL.md) | 計画や仕様を依存関係つきのチケットに分ける |
| [triage](.agents/skills/triage/SKILL.md) | 課題や外部PRを分類・検証し、作業用の概要を作る |
| [wait-what](.agents/skills/wait-what/SKILL.md) | 伝わらなかった説明を別の形で伝え直す |
| [wayfinder](.agents/skills/wayfinder/SKILL.md) | 大規模な作業を追跡可能な計画に分解する |
| [wizard](.agents/skills/wizard/SKILL.md) | 人が手作業で行う設定や移行を案内するBashウィザードを作る |
| [writing-beats](.agents/skills/writing-beats/SKILL.md) | 素材を、用語の説明を含む記事の展開に組み立てる |
| [writing-for-agents](.agents/skills/writing-for-agents/SKILL.md) | エージェント向けの指示やスキル文書を書く |
| [writing-fragments](.agents/skills/writing-fragments/SKILL.md) | 素材から構成を決める前の断片を集める |
| [writing-shape](.agents/skills/writing-shape/SKILL.md) | 素材を段落単位で記事にまとめる |

#### その他のスキル

以下はMatt Pocock以外の配布元から導入したスキルです。

| スキル | 配布元 | 内容 |
| --- | --- | --- |
| [adversarial-review](.agents/skills/adversarial-review/SKILL.md) | [poteto/noodle](https://github.com/poteto/noodle) | 別の視点から計画や変更を批判的に検証する |
| [git-commit](.agents/skills/git-commit/SKILL.md) | [github/awesome-copilot](https://github.com/github/awesome-copilot) | 変更を確認し、Conventional Commits形式でコミットする |
| [natural-japanese](.agents/skills/natural-japanese/SKILL.md) | [coji/natural-japanese](https://github.com/coji/natural-japanese) | 日本語の文書を執筆・推敲し、表現を診断する |
| [web-design-guidelines](.agents/skills/web-design-guidelines/SKILL.md) | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | UIをアクセシビリティやWebインターフェースの指針に照らして確認する |

## このリポジトリの構成

- `platforms/macos/`: macOSのパッケージとStow適用
- `platforms/common/`: macOS・Ubuntu・Arch Linux共通のStow適用
- `platforms/ubuntu/`: Ubuntuのパッケージ導入
- `platforms/arch/`: Arch Linuxのパッケージ導入
- `platforms/windows/`: Windowsのパッケージとリンク処理
- `home/shell/`: bash、zsh、PowerShellなどのシェル設定
- `home/terminal/`: ターミナル設定
- `home/config/`: Git、Neovim、GlazeWMなどのアプリケーション設定
- `config/kanata/`: Kanataの設定、生成物、変換処理、テスト
- `config/kanata/scripts/`: Kanata設定の変換スクリプト
- `config/kanata/tests/`: Kanata変換スクリプトのテスト
- `.agents/skills/`: Skills CLIで導入できるAIエージェント用スキル
