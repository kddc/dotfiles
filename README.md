# dotfiles

Meine Shell-Config für macOS (iTerm) und Linux-Server (pladsly-dev, IntelliJ-Remote-Terminal).
Alles lebt in der Shell, nicht im Terminal – deshalb sieht es überall gleich aus.

| Was | Wofür |
|---|---|
| **zsh** (ohne oh-my-zsh) | schlanke `.zshrc`, startet schnell |
| **starship** | Prompt: Host (auf Servern), Pfad, Branch, Git-Status, +/- Zeilen, Node-Version, Laufzeit |
| **atuin** | `Ctrl+R` – durchsuchbare History mit Filter nach Verzeichnis/Host |
| **fzf** | `Ctrl+T` Datei einfügen, `Alt+C` in Ordner springen |
| **fnm** | Node-Versionen pro Projekt (`.nvmrc` / `.node-version`), wechselt automatisch beim `cd` |
| **zoxide** | `z pladsly` springt in den meistbesuchten passenden Ordner |
| **zsh-autosuggestions** | grauer Vorschlag aus der History, `→` übernimmt |
| **zsh-syntax-highlighting** | Befehle grün/rot, bevor du Enter drückst |

```
.zshrc                    → ~/.zshrc
.zsh_aliases              → ~/.zsh_aliases
.gitconfig                → ~/.gitconfig
.gitignore_global         → ~/.gitignore_global
.vimrc, .vim/             → ~/.vimrc, ~/.vim
.config/starship.toml     → ~/.config/starship.toml
.config/atuin/config.toml → ~/.config/atuin/config.toml
Brewfile                  Mac-Pakete
other/                    iTerm-Farbschema (Monokai)
install.sh                installiert Tools + setzt Symlinks
```

Nicht eingecheckt, aber automatisch geladen, wenn vorhanden:
`~/.zshrc.local` (Pfade, Secrets, Maschinen-Spezifisches) und `~/.gitconfig.local`.

---

## 1. Mac einrichten

**Voraussetzung:** [Homebrew](https://brew.sh).

```sh
# Repo nach ~/.dotfiles (falls schon dort: cd ~/.dotfiles && git pull)
git clone git@github.com:kddc/dotfiles.git ~/.dotfiles

# Tools aus dem Brewfile installieren + Symlinks setzen
~/.dotfiles/install.sh
```

Das Script sichert vorhandene Dateien nach `~/.dotfiles-backup/<datum>/` und räumt alte Links
(`~/.oh-my-zsh`, `~/.zsh_autocomp`) weg.

**Alte Pfade übernehmen:** Die alte `.zshrc` hatte conda, Android SDK, OpenJDK, Python 3.12 usw.
Was davon noch gebraucht wird, kommt in `~/.zshrc.local` – das alte File liegt im Backup-Ordner. Beispiel:

```sh
# ~/.zshrc.local
path=(/opt/homebrew/opt/openjdk@17/bin $path)
export ANDROID_HOME=$HOME/Library/Android/sdk
```

Dann `exec zsh`.

### iTerm einstellen

1. **Schrift:** Settings → Profiles → Text → Font → *JetBrainsMono Nerd Font* (13–14 pt).
   Ohne Nerd Font erscheinen statt Branch-/Node-Icons Kästchen.
2. **Wortweise springen mit ⌥←/⌥→:** Profiles → Keys → Key Mappings → Presets → *Natural Text Editing*.
3. **Alt-Taste für fzf (`Alt+C`):** Profiles → Keys → General → **Right** Option key → *Esc+*.
   Die *linke* Option-Taste auf *Normal* lassen, sonst gehen auf dem deutschen Layout `@ { } [ ] |` kaputt.
4. **Farben (optional):** Profiles → Colors → Color Presets → Import → `other/iterm_monokai.itermcolors`.
5. **iTerm-Settings versionieren (optional):** Settings → General → Settings →
   *Load settings from a custom folder* → `~/.dotfiles/iterm`.

---

## 2. pladsly-dev einrichten

Getestet auf Ubuntu 24.04 (Debian 12+ geht genauso). Braucht `git` ≥ 2.38 (wegen `zdiff3`/`updateRefs` in der Git-Config).

```sh
ssh pladsly-dev

sudo apt update && sudo apt install -y git
git clone https://github.com/kddc/dotfiles.git ~/.dotfiles   # oder git@…, falls dort ein SSH-Key liegt
~/.dotfiles/install.sh
```

Das Script installiert per apt `zsh git git-lfs curl vim zoxide unzip`, holt starship, atuin und fnm als aktuelle
Binaries nach `~/.local/bin`, fzf und die zsh-Plugins per Git und stellt die Login-Shell auf zsh um
(fragt einmal nach deinem Passwort).

Danach einmal ab- und wieder anmelden (oder `exec zsh`). Der Prompt zeigt auf dem Server
zusätzlich gelb den Hostnamen, damit du Mac und pladsly-dev nie verwechselst.

Eine Nerd Font auf dem Server ist **nicht** nötig – gerendert wird immer auf dem Mac.

---

## 3. IntelliJ (Remote-Session auf pladsly-dev)

Das Terminal der Remote-Session läuft auf pladsly-dev, also gilt dort alles aus Schritt 2.

1. **Backend neu starten**, nachdem die Login-Shell umgestellt wurde – sonst läuft das Terminal
   noch in bash. In JetBrains Gateway beim Projekt: *⋮ → Close and Stop*, dann neu verbinden.
2. Falls trotzdem bash kommt: Settings → Tools → Terminal → *Shell path* → `/usr/bin/zsh`.
3. **Schrift** (im Client auf dem Mac): Settings → Editor → Color Scheme → Console Font →
   *JetBrainsMono Nerd Font*. Bei neueren IntelliJ-Versionen ggf. zusätzlich unter Settings → Tools → Terminal.
4. **Ctrl+R** muss an die Shell gehen, nicht an „Run“: Settings → Tools → Terminal →
   *Override IDE shortcuts* aktiv lassen (Standard).

---

## 4. Node mit fnm

Node kommt nicht mehr über Homebrew (`node@22` usw.), sondern über fnm. Einmal pro Rechner:

```sh
fnm install 24
fnm default 24
```

Im Projekt die Version festlegen und committen – dann nutzen Mac, pladsly-dev und CI dieselbe:

```sh
echo 24 > .nvmrc
```

Beim `cd` ins Projekt wechselt fnm automatisch (und fragt, falls die Version fehlt).
pnpm kommt auf dem Mac per Homebrew; auf Linux mit Node 24 per `corepack enable pnpm`.

**Umstieg vom alten Brew-Node:** `brew uninstall node@22 && brew autoremove`.

---

## 5. Im Alltag

| Taste / Befehl | Funktion |
|---|---|
| `Ctrl+R` | History durchsuchen (atuin). Erneut `Ctrl+R` im Fenster: Filter global → Host → Session → Verzeichnis. `Enter` übernimmt zum Editieren, `Tab` auch |
| `↑` / `↓` | History-Suche nach dem, was schon getippt ist |
| `→` | grauen Vorschlag übernehmen |
| `Ctrl+T` | Datei per fzf auswählen und einfügen |
| `Alt+C` (rechte ⌥) | Unterordner per fzf auswählen und reinspringen |
| `z <teil>` | zoxide: z. B. `z plad` → `~/Projects/pladsly` |
| `Ctrl+X Ctrl+E` | aktuelle Zeile in vim bearbeiten |
| `..`, `...` | Ordner hoch |
| `gst`, `gdf`, `gap`, `glg` … | Git-Aliases, siehe `.zsh_aliases` |
| `git cleanup` | gemergte lokale Branches löschen |

Ein Leerzeichen vor einem Befehl hält ihn aus der zsh-History raus. atuin filtert erkennbare
Secrets (Tokens, Keys) automatisch.

**Optional:** atuin kann die History zwischen Mac und pladsly-dev syncen – mit eigenem Server im
Homelab (`sync_address` in `.config/atuin/config.toml`) oder dem gehosteten Dienst (`atuin register`).

---

## 6. Aktualisieren

```sh
dotfiles-update     # = git pull im Repo + install.sh (Mac: brew bundle, Linux: neueste Binaries)
```

Änderungen an der Config direkt in `~/.dotfiles` machen, committen, pushen und auf dem anderen
Rechner `dotfiles-update` ausführen.

---

## 7. Probleme

- **Kästchen statt Icons:** Nerd Font im jeweiligen Terminal nicht gesetzt (iTerm bzw. IntelliJ-Client).
- **IntelliJ-Terminal startet bash:** Backend neu starten (siehe 3.1) oder Shell-Pfad setzen.
- **`Alt+C` tippt `ç`:** rechte Option-Taste in iTerm auf *Esc+* stellen.
- **Completion wirkt veraltet:** `rm ~/.cache/zsh/zcompdump && exec zsh`.
- **Altes Setup zurück:** Dateien liegen in `~/.dotfiles-backup/<datum>/`.
