# Ubuntuのセットアップ

Ubuntuを新しい端末にセットアップする手順です。Gitがインストールされていない状態から始めます。

## 前提

- インターネットに接続できること
- `sudo`を使えるユーザーであること
- dotfilesを配置する場所を決めていること(以下では`~/dotfiles`を使います)

## 1. Gitをインストールする

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates git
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
sh platforms/ubuntu/install.sh
```

スクリプトは`platforms/ubuntu/packages.txt`に記載したパッケージをAPTから導入し、GNU Stowで設定ファイルをホームディレクトリへリンクします。APTの有効なリポジトリにないパッケージは警告してスキップします。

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

既存のファイルがある場合、リンク処理は上書きせず、最後にエラーをまとめて表示します。必要なファイルを退避してから、`sh platforms/ubuntu/install.sh`を再実行してください。
