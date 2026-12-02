# Wird am Ende der .zshrc geladen. Hier landen alle weiteren Anpassungen.

# ⌥← / ⌥→ wortweise (Variante, die iTerm/IntelliJ ohne Esc-Mapping senden)
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

# ⌘← / ⌘→ bzw. Pos1/Ende in allen gängigen Varianten
bindkey '^A' beginning-of-line
bindkey '^E' end-of-line
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[1;9D' beginning-of-line
bindkey '^[[1;9C' end-of-line
