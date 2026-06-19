#Requires -Version 5.1
<#
.SYNOPSIS
  Windows 向け dotfiles セットアップスクリプト。

.DESCRIPTION
  ターミナルは WezTerm。macOS の Ghostty と極力同じ設定になるよう
  .config/wezterm/wezterm.lua を配置する。
  必要ツールを winget で導入し、各設定ファイルをシンボリックリンクで配置する。

.NOTES
  シンボリックリンク作成には「開発者モード」または管理者権限が必要。
  設定 > プライバシーとセキュリティ > 開発者向け > 開発者モード を ON にしておくこと。

.EXAMPLE
  pwsh -ExecutionPolicy Bypass -File .\install.ps1
#>

[CmdletBinding()]
param(
  # ツールのインストールをスキップしてリンクのみ張る
  [switch]$SkipInstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$DotfilesDir = $PSScriptRoot

function Write-Info    { param($m) Write-Host "[install] $m" -ForegroundColor Green }
function Write-Warn    { param($m) Write-Host "[warning] $m" -ForegroundColor Yellow }
function Write-ErrExit { param($m) Write-Host "[error] $m"   -ForegroundColor Red; exit 1 }

# ─── Symlink ヘルパー ─────────────────────────────────────────────────────────
function New-Symlink {
  param(
    [Parameter(Mandatory)] [string]$Source,
    [Parameter(Mandatory)] [string]$Target
  )

  if (-not (Test-Path $Source)) {
    Write-Warn "ソースが存在しないためスキップ: $Source"
    return
  }

  # 親ディレクトリを用意
  $parent = Split-Path -Parent $Target
  if ($parent -and -not (Test-Path $parent)) {
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
  }

  $item = Get-Item $Target -Force -ErrorAction SilentlyContinue
  if ($item) {
    # 既存のシンボリックリンクは張り替え
    if ($item.LinkType -eq "SymbolicLink") {
      Remove-Item $Target -Force -Recurse -ErrorAction SilentlyContinue
    } else {
      # 実体は .bak に退避
      $backup = "$Target.bak"
      Write-Warn "既存の $Target を $backup に退避"
      if (Test-Path $backup) { Remove-Item $backup -Force -Recurse }
      Move-Item $Target $backup -Force
    }
  }

  try {
    New-Item -ItemType SymbolicLink -Path $Target -Target $Source -Force | Out-Null
    Write-Info "Linked $Target -> $Source"
  } catch {
    Write-Warn "シンボリックリンクの作成に失敗しました。開発者モードを ON にするか、管理者として実行してください。"
    Write-ErrExit $_.Exception.Message
  }
}

# ─── ツールのインストール (winget) ────────────────────────────────────────────
function Install-Tools {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Warn "winget が見つかりません。App Installer を Microsoft Store から導入するか、手動でツールを入れてください。"
    return
  }

  # id = winget package id
  $packages = @(
    @{ name = "WezTerm";          id = "wez.wezterm" },
    @{ name = "Neovim";           id = "Neovim.Neovim" },
    @{ name = "Starship";         id = "Starship.Starship" },
    @{ name = "lazygit";          id = "JesseDuffield.lazygit" },
    @{ name = "delta";            id = "dandavison.delta" },
    @{ name = "Git";              id = "Git.Git" },
    @{ name = "GitHub CLI";       id = "GitHub.cli" },
    @{ name = "fzf";              id = "junegunn.fzf" },
    @{ name = "JetBrainsMono NF"; id = "DEVCOM.JetBrainsMonoNerdFont" }
  )

  foreach ($pkg in $packages) {
    $installed = winget list --id $pkg.id -e --accept-source-agreements 2>$null |
      Select-String -SimpleMatch $pkg.id
    if ($installed) {
      Write-Info "$($pkg.name) は導入済み"
      continue
    }
    Write-Info "Installing $($pkg.name) ($($pkg.id)) ..."
    winget install --id $pkg.id -e --silent `
      --accept-source-agreements --accept-package-agreements
  }
}

# ─── メイン ───────────────────────────────────────────────────────────────────
if (-not $SkipInstall) {
  Install-Tools
}

# config の配置先 (Windows のデフォルトパスに合わせる)
$home_         = $HOME
$localAppData  = $env:LOCALAPPDATA
$appData       = $env:APPDATA

# WezTerm: ~/.config/wezterm/wezterm.lua を参照する
New-Symlink "$DotfilesDir\.config\wezterm"       "$home_\.config\wezterm"

# Neovim: %LOCALAPPDATA%\nvim
New-Symlink "$DotfilesDir\.config\nvim"          "$localAppData\nvim"

# lazygit: %APPDATA%\lazygit (os.UserConfigDir = Roaming)
New-Symlink "$DotfilesDir\.config\lazygit"       "$appData\lazygit"

# Starship: ~/.config/starship.toml
New-Symlink "$DotfilesDir\.config\starship.toml" "$home_\.config\starship.toml"

# PowerShell profile
New-Symlink "$DotfilesDir\.config\powershell\profile.ps1" $PROFILE

Write-Info "All done! 🎉"
Write-Info "新しい WezTerm / PowerShell を開いて反映を確認してください。"
