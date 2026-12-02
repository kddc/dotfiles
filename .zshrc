# ~/.zshrc — verwaltet in ~/.dotfiles (Mac + Linux)
# Maschinenspezifisches & Secrets gehören in ~/.zshrc.local (nicht eingecheckt).

DOTFILES="${${(%):-%x}:A:h}"   # Repo-Pfad, aufgelöst über den Symlink

# --- PATH -------------------------------------------------------------------
typeset -U path fpath          # keine doppelten Einträge

if [[ -d /opt/homebrew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi

path=(
  $HOME/.local/bin
  $HOME/.fzf/bin
  $path
)

# JetBrains Toolbox (`idea .` usw.)
[[ -d "$HOME/Library/Application Support/JetBrains/Toolbox/scripts" ]] \
  && path+=("$HOME/Library/Application Support/JetBrains/Toolbox/scripts")

# --- oh-my-zsh --------------------------------------------------------------
# Liefert Keybindings, Completion, Ordner-Navigation und git-Aliases wie bisher.
# Kein Theme – den Prompt macht starship (weiter unten).
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
DISABLE_AUTO_UPDATE="true"          # Updates über `dotfiles-update`
ZSH_DISABLE_COMPFIX=true
plugins=(git)
[[ -r $ZSH/oh-my-zsh.sh ]] && source $ZSH/oh-my-zsh.sh

# --- Basics -----------------------------------------------------------------
export EDITOR=vim VISUAL=vim PAGER=less
export LANG="${LANG:-en_US.UTF-8}"

# Auf Linux-Servern den Hostnamen im Prompt zeigen (siehe starship.toml)
[[ $OSTYPE == linux* ]] && export DOTFILES_SHOW_HOST=1

# --- Deine bisherigen Einstellungen (1:1 aus der alten .zshrc) --------------
autoload -U zmv
unsetopt cshjunkiequotes
setopt histignoredups
setopt histignorespace
setopt interactivecomments
setopt noclobber
setopt extendedglob

bindkey '^I' complete-word
WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'
bindkey -e
bindkey '^?' backward-delete-char
bindkey '^[[1~' beginning-of-line
bindkey '^[[5~' up-line-or-history
bindkey '^[[3~' delete-char
bindkey '^[[4~' end-of-line
bindkey '^[[6~' down-line-or-history
bindkey '^[[A' up-line-or-search
bindkey '^[[D' backward-char
bindkey '^[[B' down-line-or-search
bindkey '^[[C' forward-char
bindkey '^[[1;3D' backward-word   # ⌥←
bindkey '^[[1;3C' forward-word    # ⌥→

# Nur Befehle in die History, die es auch gibt (keine Tippfehler)
zshaddhistory() { whence ${${(z)1}[1]} >| /dev/null || return 1 }

# --- Aliases ----------------------------------------------------------------
[[ -r ~/.zsh_aliases ]] && source ~/.zsh_aliases

# --- Tools ------------------------------------------------------------------
if (( $+commands[fzf] )); then
  source <(fzf --zsh)               # Ctrl+R History, Ctrl+T Dateien
  bindkey '^G' fzf-cd-widget        # Ctrl+G Ordner springen
fi
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"        # z <teil-des-pfads>
(( $+commands[fnm] ))      && eval "$(fnm env --use-on-cd --shell zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"

# --- Plugins (Syntax-Highlighting muss zuletzt geladen werden) --------------
_dotfiles_source_first() {
  local f; for f in "$@"; do [[ -r $f ]] && { source "$f"; return 0; }; done
}
_dotfiles_source_first \
  $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  ~/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
_dotfiles_source_first \
  $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  ~/.local/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# --- Lokale Overrides (nicht eingecheckt) -----------------------------------
for _f in ~/.zshrc.local ~/.app_config_vars ~/.local_zsh_aliases; do
  [[ -r $_f ]] && source $_f
done
unset _f
[[ -r "$DOTFILES/zsh/custom.zsh" ]] && source "$DOTFILES/zsh/custom.zsh"
