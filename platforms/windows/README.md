# Windowsのセットアップ

Windowsを新しい端末にセットアップする手順です。GitとScoopがインストールされていない状態から始めます。通常権限のPowerShellで実行してください。

## 前提

- インターネットに接続できること
- PowerShell 5.1以降を使えること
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
```

## 2. Gitをインストールする

```powershell
scoop install git
git --version
```

Gitがすでに使える場合は、この手順を飛ばしてください。インストール後に`git`が見つからない場合は、PowerShellを開き直してください。

## 3. リポジトリを取得する

```powershell
git clone https://github.com/r-waki/dotfiles.git "$HOME\dotfiles"
Set-Location "$HOME\dotfiles"
git status
```

## 4. Gitのユーザー設定を適用する

```powershell
.\platforms\windows\setup.ps1 -WhatIf
.\platforms\windows\setup.ps1
```

既存のGit設定と異なる値がある場合、スクリプトは設定を変更せず停止します。既存値を確認してから再実行してください。

## 5. パッケージを導入する

```powershell
.\platforms\windows\install.ps1
```

Scoopのバケットとパッケージは`platforms/windows/scoopfile.json`に定義しています。

## 6. 設定ファイルをリンクする

```powershell
.\platforms\windows\link.ps1 -WhatIf
.\platforms\windows\link.ps1
```

既存のファイルは上書きしません。必要なファイルを退避してから再実行してください。シンボリックリンクの作成には、Windowsの開発者モードを有効にするか、管理者権限が必要な場合があります。
