# MacDotfiles

macOS dotfiles with Gruvbox Dark theme. XDG Base Directory compliant. Ported from [ArchDotfiles](https://github.com/brvtl/ArchDotfiles).

## Quick Start

```bash
git clone git@github.com:brvtl/MacDotfiles.git ~/code/MacDotfiles
cd ~/code/MacDotfiles
./install.sh            # everything
./install.sh packages   # just `brew bundle` from Brewfile
./install.sh macos      # just macOS settings (macos/defaults.sh)
```

**Work machine:** `DOTFILES_PROFILE=work ./install.sh`. The profile is saved in
`~/.config/dotfiles/profile`, so later runs remember it. On work, install.sh:
- installs packages from a gitignored `Brewfile.work` you keep on that Mac (falls
  back to the shared `Brewfile` if there isn't one). Run it by hand with
  `brew bundle --file=Brewfile.work`.
- writes a gitignored `git/config.local` with your work email and signing off.
- leaves `~/.claude/settings.json` as a local file instead of linking the repo's
  (an existing link from an earlier install becomes a copy).
Extra tmux project folders go in `SESSIONIZER_ROOTS` in the gitignored `zsh/.zshrc.local`.

Refresh the Brewfile after installing things: `brew bundle dump --file=Brewfile --force --no-vscode --no-go --no-cargo --no-uv`

## What's Included

- **Brewfile** - every Homebrew formula, cask and tap on the Mac
- **macOS settings** - keyboard repeat, Dock, Finder, screenshots (`macos/defaults.sh`)
- **ZSH** - Oh My Zsh + Starship prompt + aliases/functions
- **Ghostty** - main terminal (Gruvbox; Cmd+h/j/k/l, Cmd+1–9, Cmd+o send Alt for tmux, since Option belongs to AeroSpace)
- **Alacritty** - backup terminal
- **Raycast** - script commands in `raycast/scripts` (add the folder in Raycast → Settings → Extensions → Script Commands)
- **Git** - 1Password SSH signing, GitHub CLI credentials, delta pager
- **LazyGit** - Terminal UI for git
- **tmux** - oh-my-tmux + Gruvbox pill status bar, resurrect/continuum, fzf session picker, searchable cheatsheet (`prefix ?`), every terminal starts in tmux
- **Doom Emacs** - Go, Python, JS/TS, Terraform, Magit
- **AeroSpace** - i3-style tiling ported from ArchDotfiles (mod = Option, where Super sits on a PC keyboard: `hjkl` focus, `shift+hjkl` move, `1`–`0` workspaces, `r` resize). ⌥/ opens the cheatsheet, ⌥⇧d/g/a/u/i/o/m toggle Discord/Grok Bot/Spotify/Muse/Claude/Claude Duet/Messages as i3-style scratchpads. SketchyBar replaces the auto-hidden macOS menu bar (`macos/defaults.sh`) with workspaces, battery and clock; JankyBorders draws the focus border. Personal and work profiles (Teams on 4, Outlook on 5); quit AeroSpace from the menu bar to go back to normal windows
- **Starship** - Cross-shell prompt
- **Claude Code** - AI dev tool config + agents

## Layout

Everything lives under `~/.config/` via directory symlinks:

```
~/.zshenv                    (real file — bootstraps ZDOTDIR)
~/.config/zsh/               -> repo/zsh/
~/.config/git/               -> repo/git/
~/.config/alacritty/         -> repo/alacritty/
~/.config/ghostty/           -> repo/ghostty/
~/.config/starship/          -> repo/starship/
~/.config/lazygit/           -> repo/lazygit/
~/.config/tmux/              -> repo/tmux/
~/.config/doom/              -> repo/doom/
~/.config/aerospace/         -> repo/aerospace/
~/.config/sketchybar/        -> repo/sketchybar/
~/.config/cheatsheet/        -> repo/cheatsheet/ (Mac keys, shown with the tmux sheet by ⌥/)
~/.claude                    -> ~/.config/claude/ (real dir; settings.json, commands/, statusline -> repo/claude/)
```

Data stored in XDG locations:

```
~/.local/share/oh-my-zsh/    Oh My Zsh
~/.local/share/mise/         mise version manager
~/.local/state/zsh/history   ZSH history
```

The install script handles migration from legacy `~/.*` locations automatically.
