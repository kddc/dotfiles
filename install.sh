#!/usr/bin/env bash
# Dotfiles installieren — macOS (Homebrew) und Debian/Ubuntu (apt).
# Mehrfach ausführbar: bestehende Dateien werden nach ~/.dotfiles-backup/<zeit>/ verschoben.
#
#   ./install.sh               Tools installieren + Symlinks setzen
#   ./install.sh --links-only  nur Symlinks setzen
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
LINKS_ONLY=false
[[ "${1:-}" == "--links-only" ]] && LINKS_ONLY=true

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*"; }

# --- Tools -----------------------------------------------------------------
install_macos() {
  if ! command -v brew >/dev/null; then
    warn "Homebrew fehlt — zuerst installieren: https://brew.sh"; exit 1
  fi
  info "brew bundle"
  # Bei Fehlern weitermachen, damit die Symlinks trotzdem gesetzt werden
  brew bundle --file="$DOTFILES/Brewfile" || warn "brew bundle mit Fehlern — Ausgabe oben prüfen"
}

# Neueste Release-Binary von GitHub nach ~/.local/bin
gh_binary() {  # <owner/repo> <asset-name> <binary>
  local tmp; tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/$1/releases/latest/download/$2" | tar -xz -C "$tmp"
  install -m 755 "$(find "$tmp" -type f -name "$3" | head -1)" "$HOME/.local/bin/$3"
  rm -rf "$tmp"
}

git_sync() {  # <url> <dir>
  if [[ -d "$2/.git" ]]; then git -C "$2" pull -q --ff-only
  else git clone -q --depth 1 "$1" "$2"; fi
}

install_linux() {
  local arch; arch="$(uname -m)"   # x86_64 | aarch64

  if command -v apt-get >/dev/null; then
    info "apt: zsh git git-lfs curl vim zoxide unzip"
    sudo apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
      -o Dpkg::Options::=--force-confold zsh git git-lfs curl vim zoxide unzip ca-certificates
  else
    warn "Kein apt — bitte zsh, git, git-lfs, curl, vim, zoxide und unzip selbst installieren."
  fi

  mkdir -p "$HOME/.local/bin" "$HOME/.local/share/zsh/plugins"

  info "starship";  gh_binary starship/starship "starship-$arch-unknown-linux-musl.tar.gz" starship
  info "fnm"
  local fnm_asset="fnm-linux.zip" tmp
  [[ $arch == aarch64 ]] && fnm_asset="fnm-arm64.zip"
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/Schniz/fnm/releases/latest/download/$fnm_asset" -o "$tmp/fnm.zip"
  unzip -q -o "$tmp/fnm.zip" -d "$tmp"
  install -m 755 "$tmp/fnm" "$HOME/.local/bin/fnm"
  rm -rf "$tmp"
  # fzf aus Git — die apt-Version ist für `fzf --zsh` meist zu alt
  info "fzf";       git_sync https://github.com/junegunn/fzf.git "$HOME/.fzf"
                    "$HOME/.fzf/install" --bin >/dev/null

  info "zsh-Plugins"
  git_sync https://github.com/zsh-users/zsh-autosuggestions \
    "$HOME/.local/share/zsh/plugins/zsh-autosuggestions"
  git_sync https://github.com/zsh-users/zsh-syntax-highlighting \
    "$HOME/.local/share/zsh/plugins/zsh-syntax-highlighting"

  if [[ "$(basename "${SHELL:-}")" != "zsh" ]]; then
    info "Login-Shell auf zsh umstellen (fragt nach deinem Passwort)"
    chsh -s "$(command -v zsh)" || warn "chsh fehlgeschlagen — manuell: chsh -s $(command -v zsh)"
  fi
}

# --- Symlinks --------------------------------------------------------------
link() {  # <pfad-im-repo> <ziel>
  local src="$DOTFILES/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]] && return 0
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    warn "Backup: $dst → $BACKUP/"
  fi
  ln -s "$src" "$dst"
  info "Link: $dst"
}

cleanup_legacy() {
  # Reste des alten Setups: Links ins Repo (oh-my-zsh-Submodule, .zsh_autocomp)
  local f
  for f in "$HOME/.oh-my-zsh" "$HOME/.zsh_autocomp"; do
    if [[ -L "$f" ]]; then rm "$f"; info "Alter Link entfernt: $f"; fi
  done
}

install_common() {
  # oh-my-zsh (nur als Basis für Keybindings/Completion/git-Aliases, Prompt macht starship)
  info "oh-my-zsh"
  git_sync https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  # Markieren mit Shift auf der Kommandozeile (geladen in zsh/custom.zsh)
  info "zsh-shift-select"
  mkdir -p "$HOME/.local/share/zsh/plugins"
  git_sync https://github.com/jirutka/zsh-shift-select.git \
    "$HOME/.local/share/zsh/plugins/zsh-shift-select"
}

# --- Los -------------------------------------------------------------------
cleanup_legacy
if ! $LINKS_ONLY; then
  case "$(uname -s)" in
    Darwin) install_macos ;;
    Linux)  install_linux ;;
    *)      warn "Unbekanntes OS — überspringe Tool-Installation" ;;
  esac
  install_common
fi

link .zshenv                  "$HOME/.zshenv"
link .zshrc                   "$HOME/.zshrc"
link .zsh_aliases             "$HOME/.zsh_aliases"
link .gitconfig               "$HOME/.gitconfig"
link .gitignore_global        "$HOME/.gitignore_global"
link .vimrc                   "$HOME/.vimrc"
link .vim                     "$HOME/.vim"
link .config/starship.toml    "$HOME/.config/starship.toml"

info "Fertig. Neue Shell starten: exec zsh"
