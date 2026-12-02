# Editor-Komfort für die Kommandozeile. Wird am Ende der .zshrc geladen.
# Gilt in iTerm, im IntelliJ-Terminal und auf pladsly-dev gleich.

# --- Cursor bewegen --------------------------------------------------------
bindkey '^[[1;3D' backward-word          # ⌥←  Wort zurück
bindkey '^[[1;3C' forward-word           # ⌥→  Wort vor
bindkey '^A'      beginning-of-line      # ⌘←  (iTerm-Mapping 0x01)
bindkey '^E'      end-of-line            # ⌘→  (iTerm-Mapping 0x05)
bindkey '^[[H'    beginning-of-line      # Pos1
bindkey '^[[F'    end-of-line            # Ende

# --- Löschen ---------------------------------------------------------------
bindkey '^[^?'    backward-kill-word     # ⌥⌫  Wort löschen
bindkey '^U'      backward-kill-line     # ⌘⌫  bis Zeilenanfang (iTerm-Mapping 0x15)
bindkey '^[[3;3~' kill-word              # ⌥⌦  Wort vorwärts löschen
bindkey '^_'      undo                   # ⌘Z  rückgängig (iTerm-Mapping 0x1f)

# --- Mehrzeilige Befehle ---------------------------------------------------
# ⇧↩ fügt einen Zeilenumbruch ein statt auszuführen (iTerm-Mapping 0x1b 0x0d).
# Danach springen ↑/↓ zwischen den Zeilen; in der ersten/letzten Zeile durch die History.
bindkey '^[^M'    self-insert-unmeta

# --- Markieren mit Shift (wie in Editoren) ---------------------------------
# ⇧←/→ Zeichen, ⌥⇧←/→ Wörter, ⇧↑/↓ Zeilen, ⇧Pos1/Ende bis Zeilenrand.
# Tippen ersetzt die Markierung, ⌫/⌦ löscht sie.
for _f in \
  $HOMEBREW_PREFIX/share/zsh-shift-select/zsh-shift-select.plugin.zsh \
  ~/.local/share/zsh/plugins/zsh-shift-select/zsh-shift-select.plugin.zsh; do
  [[ -r $_f ]] && { source $_f; break; }
done
unset _f

# ⌥⇧←/→ und Ctrl⇧←/→ auf jedem System binden – auf pladsly-dev (Linux) kommen
# vom Mac aus die ⌥-Sequenzen an, das Plugin bindet dort sonst nur die Ctrl-Variante.
if (( ${+widgets[shift-select::backward-word]} )); then
  for _k _w in '^[[1;4D' backward-word '^[[1;4C' forward-word \
               '^[[1;6D' backward-word '^[[1;6C' forward-word; do
    bindkey -M emacs        $_k shift-select::$_w
    bindkey -M shift-select $_k shift-select::$_w
  done
  unset _k _w
fi
