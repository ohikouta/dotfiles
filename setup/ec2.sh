#!/usr/bin/env bash
# Amazon Linux 2023（aarch64）の EC2 に、開発環境を作る。何度実行しても同じ結果になる。
# 使い方: bash ~/.config/setup/ec2.sh
set -euo pipefail

if [ "$(uname -m)" != "aarch64" ]; then
  echo "aarch64 以外は対象外です: $(uname -m)" >&2
  exit 1
fi

LOCAL="$HOME/.local"
BIN="$LOCAL/bin"
OPT="$LOCAL/opt"
mkdir -p "$BIN" "$OPT"
export PATH="$BIN:$PATH"

step() { printf '\n==> %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

step "dnf のパッケージ"
sudo dnf install -y zsh tmux git gh jq htop unzip tar gcc make wget

step "git の設定（SSH 形式の URL を HTTPS に読み替える）"
git config --global url."https://github.com/".insteadOf "git@github.com:"

step "dotfiles のサブモジュール（nvim）"
git -C "$HOME/.config" submodule update --init --recursive

step "Oh My Zsh とプラグイン"
clone() { [ -d "$2/.git" ] || git clone --depth 1 "$1" "$2"; }
clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
clone https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"

step "~/.zshrc（dotfiles の zsh/.zshrc を読むだけにする）"
LINE='source "$HOME/.config/zsh/.zshrc"'
if ! grep -qxF "$LINE" "$HOME/.zshrc" 2>/dev/null; then
  [ -f "$HOME/.zshrc" ] && mv "$HOME/.zshrc" "$HOME/.zshrc.bak"
  echo "$LINE" > "$HOME/.zshrc"
fi

step "nvim"
if [ ! -d "$OPT/nvim-linux-arm64" ]; then
  curl -fsSL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz | tar -xz -C "$OPT"
fi
ln -sfn "$OPT/nvim-linux-arm64/bin/nvim" "$BIN/nvim"

step "lazygit"
if ! have lazygit; then
  ver="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/jesseduffield/lazygit/releases/latest)"
  ver="${ver##*/v}"
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${ver}/lazygit_${ver}_Linux_arm64.tar.gz" | tar -xz -C "$tmp" lazygit
  install -m 0755 "$tmp/lazygit" "$BIN/lazygit"
  rm -rf "$tmp"
fi

step "fnm と Node.js（LTS）"
FNM_DIR="$LOCAL/share/fnm"
if [ ! -x "$FNM_DIR/fnm" ]; then
  curl -fsSL https://fnm.vercel.app/install | bash -s -- --install-dir "$FNM_DIR" --skip-shell
fi
"$FNM_DIR/fnm" install --lts
node_bin="$(ls -d "$FNM_DIR"/node-versions/*/installation/bin | sort -V | tail -1)"
for c in node npm npx; do ln -sfn "$node_bin/$c" "$BIN/$c"; done

step "uv"
have uv || curl -LsSf https://astral.sh/uv/install.sh | sh

step "codex"
have codex || curl -fsSL https://chatgpt.com/codex/install.sh | sh

step "ログインシェルを zsh にする"
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "/bin/zsh" ]; then
  sudo usermod -s /bin/zsh "$USER"
fi

cat <<'MSG'

完了しました。次は手で行います。
  - gh auth login                  （HTTPS）。そのあと gh auth setup-git
  - codex login --device-auth
  - 一度ログインし直す（ログインシェルの変更を反映する）
  - tmux を使うなら tmux kill-server のあと tmux new -As tte
MSG
