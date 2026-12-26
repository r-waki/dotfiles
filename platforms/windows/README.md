# Windowsのセットアップ

Windowsを新しい端末にセットアップする手順です。GitとScoopがインストールされていない状態から始めます。通常権限のPowerShellで実行してください。

## 前提

- インターネットに接続できること
- PowerShell 7以降を使えること
- dotfilesを配置する場所を決めていること(以下では`$HOME\dotfiles`を使います)

## 1. Scoopをインストールする

実行ポリシーを確認します。

```powershell
Get-ExecutionPolicy -List
```

必要な場合は、現在のユーザーの実行ポリシーを変更します。

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

Scoopをインストールします。

```powershell
irm get.scoop.sh | iex
scoop --version
pwsh --version
```

## 2. Gitをインストールする

```powershell
scoop install git
git --version
```

Gitがすでに使える場合は、この手順を飛ばしてください。インストール後に`git`が見つからない場合は、PowerShellを開き直してください。

## 3. リポジトリを取得する

GitHubへSSH公開鍵を登録済みであることを確認します。

```powershell
ssh -T github
```

```powershell
git clone github:r-waki/dotfiles.git "$HOME\dotfiles"
Set-Location "$HOME\dotfiles"
git status
```

## 4. パッケージを導入する

```powershell
.\platforms\windows\install.ps1
```

Scoopのバケットとパッケージは`platforms/windows/scoopfile.json`に定義しています。

## 5. 既存のGit設定を移行する

既存の`$HOME\.gitconfig`がある場合は、内容をローカル設定へ退避してからリンクを作成します。既存の`$HOME\.gitconfig_local`がある場合は、上書きせず内容を確認してください。

```powershell
if (Test-Path "$HOME\.gitconfig") {
    if (Test-Path "$HOME\.gitconfig_local") {
        throw "$HOME\.gitconfig_local already exists. Merge the files manually."
    }
    Copy-Item "$HOME\.gitconfig" "$HOME\.gitconfig_local"
    Remove-Item "$HOME\.gitconfig"
}
```

## 6. 設定ファイルをリンクする

```powershell
.\platforms\windows\link.ps1 -WhatIf
.\platforms\windows\link.ps1
```

PowerShellのプロファイルには、Scoopで導入した`posh-git`と`oh-my-posh`の初期化処理も含まれます。GlazeWMの設定も`$HOME\.glzr\glazewm\config.yaml`へリンクされます。リンク後に新しいPowerShellを起動してください。

既存のファイルは上書きしません。必要なファイルを退避してから再実行してください。シンボリックリンクの作成には、Windowsの開発者モードを有効にするか、管理者権限が必要な場合があります。

## 7. Gitのローカル設定を作成する

実際の名前と、GitHubのnoreplyアドレスまたは公開してよいメールアドレスを指定します。

```powershell
.\platforms\windows\setup.ps1 -UserName "Your Name" -UserEmail "your-email@example.com"
```

確認だけ行う場合は`-WhatIf`を付けます。設定は`$HOME\.gitconfig_local`に保存され、dotfilesには含まれません。既存の設定と異なる場合、スクリプトは停止して上書きしません。
