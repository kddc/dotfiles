# ~/.zshenv — verwaltet in ~/.dotfiles (Mac + Linux)
# Liest jede zsh, auch `zsh -c` über SSH ohne Login und ohne Terminal. So
# startet JetBrains Gateway das IDE-Backend, und alles, was es startet (Claude
# Code, dessen xclip-Ersatz fürs Bild-Einfügen), erbt diesen PATH. ~/.zshrc
# liest so eine Shell nicht, bash las dafür ~/.profile.
typeset -U path
path=($HOME/.local/bin $path)
