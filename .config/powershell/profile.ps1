# =============================================================================
# PowerShell profile (Windows)
# .zshrc のエイリアス / プロンプト設定を可能な範囲で移植したもの。
# install.ps1 から $PROFILE にシンボリックリンクされる。
# =============================================================================

# ─── Editor ───────────────────────────────────────────────────────────────────
$env:EDITOR = "nvim"

# ─── Aliases ──────────────────────────────────────────────────────────────────
# PowerShell の組み込みエイリアス (gc=Get-Content, gp=Get-ItemProperty 等) は
# 関数より優先度が高いので、衝突するものは先に削除しておく。
$conflicts = @("gc", "gp", "gcm", "gci", "gl", "gcs", "gpl")
foreach ($name in $conflicts) {
  if (Test-Path "Alias:$name") {
    Remove-Item "Alias:$name" -Force -ErrorAction SilentlyContinue
  }
}

function ll { Get-ChildItem -Force @args }

if (Get-Command kubectl -ErrorAction SilentlyContinue) {
  function k { kubectl @args }
}

# git
function gpl  { git pull @args }
function gp   { git push @args }
function gs   { git status @args }
function gc   { git checkout @args }
function gcm  { git commit -m @args }
function gadd { git add @args }
function glog { git log --oneline @args }
function gitmerge { git merge @args }

# ─── git-wt ───────────────────────────────────────────────────────────────────
if (Get-Command git -ErrorAction SilentlyContinue) {
  $wtInit = (git wt --init powershell 2>$null)
  if ($wtInit) {
    Invoke-Expression ($wtInit -join "`n")
    git config wt.basedir "../{gitroot}-worktrees"  2>$null | Out-Null
  }
}

# ─── Prompt (Starship) ────────────────────────────────────────────────────────
if (Get-Command starship -ErrorAction SilentlyContinue) {
  Invoke-Expression (&starship init powershell)
}
