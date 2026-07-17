# ─── OS detection ─────────────────────────────────────────────────────────────
# macOS と Linux(WSL Ubuntu 含む) で共通利用できるよう $OSTYPE で分岐する。
case "$OSTYPE" in
  darwin*) IS_MAC=1 ;;
  linux*)  IS_LINUX=1 ;;
esac

# ─── Homebrew ─────────────────────────────────────────────────────────────────
if [[ -n "$IS_MAC" ]]; then
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
elif [[ -n "$IS_LINUX" ]]; then
  # Linuxbrew (https://docs.brew.sh/Homebrew-on-Linux)
  if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  fi
fi

# ─── Go ───────────────────────────────────────────────────────────────────────
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"

# ─── Node (nodebrew) ──────────────────────────────────────────────────────────
export PATH="$HOME/.nodebrew/current/bin:$PATH"

# ─── Rust ─────────────────────────────────────────────────────────────────────
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

# ─── Flutter ──────────────────────────────────────────────────────────────────
export PATH="$HOME/development/flutter/bin:$PATH"

# ─── OpenSSL (homebrew, macOS のみ) ───────────────────────────────────────────
if [[ -n "$IS_MAC" ]]; then
  export PATH="/opt/homebrew/opt/openssl@3/bin:$PATH"
fi

# ─── Kubernetes ───────────────────────────────────────────────────────────────
export KUBECONFIG=~/.kube/config

# ─── Editor ───────────────────────────────────────────────────────────────────
export EDITOR="nvim"

# ─── pnpm ─────────────────────────────────────────────────────────────────────
if [[ -n "$IS_MAC" ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# ─── Android SDK ──────────────────────────────────────────────────────────────
if [[ -n "$IS_MAC" ]]; then
  export ANDROID_HOME="$HOME/Library/Android/sdk"
else
  export ANDROID_HOME="$HOME/Android/Sdk"
fi
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

# ─── TinyGo ───────────────────────────────────────────────────────────────────
export PATH="$PATH:$HOME/.tinygo/bin"

# ─── Vite+ ────────────────────────────────────────────────────────────────────
[ -f "$HOME/.vite-plus/env" ] && . "$HOME/.vite-plus/env"

# ─── Antigravity ──────────────────────────────────────────────────────────────
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# ─── TiCloud CLI ──────────────────────────────────────────────────────────────
export PATH="$PATH:$HOME/.ticloud/bin"

# ─── Local bin ────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# ─── Aliases ──────────────────────────────────────────────────────────────────
# ls の色付けフラグは BSD(macOS) と GNU(Linux) で異なる
if [[ -n "$IS_MAC" ]]; then
  alias ls='ls -FG'
else
  alias ls='ls -F --color=auto'
fi
alias ll='ls -alFh'

alias k='kubectl'

alias gpl='git pull'
alias gp='git push'
alias gs='git status'
alias gc='git checkout'
alias gcm='git commit -m'
alias gadd='git add'
alias glog='git log --oneline'
alias gitmerge='git merge'

# Docker のクリーンアップ (macOS は Docker Desktop の VM データも削除)
if [[ -n "$IS_MAC" ]]; then
  alias docker-rm='docker system prune && rm -rf ~/Library/Containers/com.docker.docker/Data/vms'
else
  alias docker-rm='docker system prune'
fi

# ─── Kiro shell integration ───────────────────────────────────────────────────
[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

# ─── git-wt ───────────────────────────────────────────────────────────────────
# wt.hook はプロジェクトごとにパッケージマネージャ等が異なるため、ここでは設定しない。
# 各リポジトリで `git config --add wt.hook "..."` を個別に設定すること。
if command -v git-wt >/dev/null 2>&1 || git wt --version >/dev/null 2>&1; then
  eval "$(git wt --init zsh)"
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git config wt.basedir "../{gitroot}-worktrees"
    git config --get-all wt.copy 2>/dev/null | grep -qx ".vscode/" || git config --add wt.copy ".vscode/"
  fi
fi

# ─── Prompt (Starship) ────────────────────────────────────────────────────────
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
