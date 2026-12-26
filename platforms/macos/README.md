# macOSのセットアップ

macOSを新しい端末にセットアップする手順です。Gitがインストールされていない状態から始めます。

## 前提

- インターネットに接続できること
- macOSの管理者パスワードを入力できること
- dotfilesを配置する場所を決めていること(以下では`~/dotfiles`を使います)

## 1. Command Line Toolsを用意する

未導入の場合は、次のコマンドを実行して画面の指示に従います。すでに導入済みの場合は、そのまま次へ進みます。

```bash
xcode-select --install
```

## 2. Homebrewをインストールする

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

インストール後、表示された指示に従ってHomebrewを`PATH`に追加します。`brew --version`が実行できることを確認してください。

## 3. Gitをインストールする

```bash
brew install git
git --version
```

## 4. リポジトリを取得する

GitHubへSSH公開鍵を登録済みであることを確認します。

```bash
ssh -T github
```

```bash
git clone github:r-waki/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
git status
```

## 5. パッケージと設定を導入する

```bash
brew bundle --file ./platforms/macos/Brewfile
sh platforms/common/stow.sh
```

`Brewfile`にはHomebrewで導入するパッケージとGNU Stowを定義しています。Stowは設定ファイルをホームディレクトリへリンクします。

## 6. Gitのローカル設定を作成する

実際の名前と、GitHubのnoreplyアドレスまたは公開してよいメールアドレスを入力します。

```bash
git config --file "$HOME/.gitconfig_local" user.name "Your Name"
git config --file "$HOME/.gitconfig_local" user.email "your-email@example.com"
```

このファイルはdotfilesに含めず、端末ごとに管理します。

## 7. 反映を確認する

新しいシェルを開くか、設定を読み込み直します。

```bash
source ~/.zshrc
```

既存のファイルがある場合、リンク処理は上書きせず、最後にエラーをまとめて表示します。必要なファイルを退避してから、`sh platforms/common/stow.sh`を再実行してください。
