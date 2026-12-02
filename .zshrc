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
  $HOME/.atuin/bin
  $path
)

# JetBrains Toolbox (`idea .` usw.)
[[ -d "$HOME/Library/Application Support/JetBrains/Toolbox/scripts" ]] \
  && path+=("$HOME/Library/Application Support/JetBrains/Toolbox/scripts")

# pnpm
if [[ $OSTYPE == darwin* ]]; then export PNPM_HOME="$HOME/Library/pnpm"
else export PNPM_HOME="$HOME/.local/share/pnpm"; fi
[[ -d $PNPM_HOME ]] && path=($PNPM_HOME $path)

# --- Basics -----------------------------------------------------------------
export EDITOR=vim VISUAL=vim PAGER=less LESS='-R -i'
export LANG="${LANG:-en_US.UTF-8}"

# Auf Linux-Servern den Hostnamen im Prompt zeigen (siehe starship.toml)
[[ $OSTYPE == linux* ]] && export DOTFILES_SHOW_HOST=1

# --- History ----------------------------------------------------------------
# atuin übernimmt Ctrl+R; die normale zsh-History bleibt als Fallback.
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history hist_ignore_all_dups hist_ignore_space \
       hist_reduce_blanks share_history

# --- Optionen ---------------------------------------------------------------
setopt interactive_comments    # Kommentare in der Kommandozeile
setopt no_clobber              # `>` überschreibt keine Dateien (`>|` erzwingt)
setopt extended_glob
setopt auto_cd                 # `..` statt `cd ..`
setopt auto_pushd pushd_ignore_dups pushd_silent
setopt no_beep

# --- Keybindings (Emacs-Modus) ----------------------------------------------
bindkey -e
WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'   # Ctrl+W / Alt+⌫ stoppen an `/`

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line

bindkey '^[[A' up-line-or-beginning-search     # ↑ sucht nach Präfix
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search   # ↓
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line  '^[[1~' beginning-of-line
bindkey '^[[F' end-of-line        '^[[4~' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;3D' backward-word  '^[b' backward-word    # ⌥←
bindkey '^[[1;3C' forward-word   '^[f' forward-word     # ⌥→
bindkey '^X^E' edit-command-line                         # Zeile in $EDITOR

# --- Completion -------------------------------------------------------------
autoload -Uz compinit
mkdir -p ~/.cache/zsh
if [[ -n ~/.cache/zsh/zcompdump(#qN.mh+24) || ! -e ~/.cache/zsh/zcompdump ]]; then
  compinit -d ~/.cache/zsh/zcompdump
else
  compinit -C -d ~/.cache/zsh/zcompdump      # max. 1x täglich neu aufbauen
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*:warnings' format '%F{red}keine Treffer für: %d%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.cache/zsh/compcache
zstyle ':completion:*' special-dirs true
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=36=31'

# --- Farben -----------------------------------------------------------------
if [[ $OSTYPE == darwin* ]]; then
  export CLICOLOR=1
else
  alias ls='ls --color=auto'
fi
alias grep='grep --color=auto'

# --- Aliases ----------------------------------------------------------------
[[ -r ~/.zsh_aliases ]] && source ~/.zsh_aliases

# --- Tools ------------------------------------------------------------------
(( $+commands[fzf] ))      && source <(fzf --zsh)              # Ctrl+T Dateien, Alt+C cd
(( $+commands[atuin] ))    && eval "$(atuin init zsh --disable-up-arrow)"   # Ctrl+R
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"        # z <teil-des-pfads>
(( $+commands[fnm] ))      && eval "$(fnm env --use-on-cd --shell zsh)"
(( $+commands[mise] ))     && eval "$(mise activate zsh)"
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
