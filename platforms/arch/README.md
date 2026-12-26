# Arch Linuxのセットアップ

Arch Linuxを新しい端末にセットアップする手順です。Gitがインストールされていない状態から始めます。

## 前提

- インターネットに接続できること
- `sudo`を使えるユーザーであること
- dotfilesを配置する場所を決めていること(以下では`~/dotfiles`を使います)

## 1. Gitをインストールする

Arch Linuxは更新とパッケージ導入を同時に行います。

```bash
sudo pacman -Syu --needed --noconfirm ca-certificates git
git --version
```

## 2. リポジトリを取得する

GitHubへSSH公開鍵を登録済みであることを確認します。

```bash
ssh -T github
```

```bash
git clone github:r-waki/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
git status
```

## 3. パッケージと設定を導入する

```bash
sh platforms/arch/install.sh
```

スクリプトは`platforms/arch/packages.txt`に記載したパッケージを標準リポジトリから導入し、GNU Stowで設定ファイルをホームディレクトリへリンクします。標準リポジトリにないパッケージは警告してスキップします。AURは使用しません。

## 4. Gitのローカル設定を作成する

実際の名前と、GitHubのnoreplyアドレスまたは公開してよいメールアドレスを入力します。

```bash
git config --file "$HOME/.gitconfig_local" user.name "Your Name"
git config --file "$HOME/.gitconfig_local" user.email "your-email@example.com"
```

このファイルはdotfilesに含めず、端末ごとに管理します。

## 5. 反映を確認する

新しいシェルを開くか、設定を読み込み直します。

```bash
source ~/.bashrc
```

既存のファイルがある場合、リンク処理は上書きせず、最後にエラーをまとめて表示します。必要なファイルを退避してから、`sh platforms/arch/install.sh`を再実行してください。
