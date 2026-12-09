#!/bin/bash
# =============================================================================
# macOS Dotfiles Installation Script
# =============================================================================
# XDG-compliant dotfiles installer. Sets up symlinks, migrates data from
# legacy locations, and installs dependencies via Homebrew.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# XDG defaults (match zsh/.zshenv)
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# =============================================================================
# PROFILE
# =============================================================================

# Machine profile, "personal" (default) or "work", kept in a machine-local
# file. `DOTFILES_PROFILE=work ./install.sh` sets it. Work installs from its own
# gitignored Brewfile.work, writes a work git identity, and leaves Claude Code's
# settings.json alone.
PROFILE_FILE="$XDG_CONFIG_HOME/dotfiles/profile"

setup_profile() {
    if [ -n "${DOTFILES_PROFILE:-}" ]; then
        case "$DOTFILES_PROFILE" in
            personal|work) ;;
            *) log_error "DOTFILES_PROFILE must be personal or work"; exit 1 ;;
        esac
        mkdir -p "$(dirname "$PROFILE_FILE")"
        echo "$DOTFILES_PROFILE" > "$PROFILE_FILE"
    fi
    PROFILE=$(cat "$PROFILE_FILE" 2>/dev/null || echo personal)
    log_info "Profile: $PROFILE"
}

# =============================================================================
# XDG DIRECTORY SETUP
# =============================================================================

setup_xdg_dirs() {
    log_info "Creating XDG directories..."

    mkdir -p "$XDG_CONFIG_HOME"
    mkdir -p "$XDG_DATA_HOME"
    mkdir -p "$XDG_STATE_HOME/zsh"
    mkdir -p "$XDG_CACHE_HOME/zsh"

    log_success "XDG directories created"
}

# =============================================================================
# ZSHENV BOOTSTRAP
# =============================================================================

setup_zshenv_bootstrap() {
    log_info "Setting up ~/.zshenv bootstrap..."

    cat > "$HOME/.zshenv" <<'EOF'
# Bootstrap ZDOTDIR — all other env vars live in $ZDOTDIR/.zshenv
export ZDOTDIR="$HOME/.config/zsh"
[ -f "$ZDOTDIR/.zshenv" ] && source "$ZDOTDIR/.zshenv"
EOF

    log_success "Created ~/.zshenv (bootstraps ZDOTDIR)"
}

# =============================================================================
# CLEANUP OLD SYMLINKS
# =============================================================================

cleanup_old_symlinks() {
    log_info "Cleaning up legacy symlinks..."

    local old_links=(
        "$HOME/.zshrc"
        "$HOME/.zsh_aliases"
        "$HOME/.zsh_exports"
        "$HOME/.zsh_functions"
        "$HOME/.gitconfig"
        "$XDG_CONFIG_HOME/git/ignore"
    )

    for link in "${old_links[@]}"; do
        if [ -L "$link" ]; then
            rm "$link"
            log_success "Removed old symlink: $link"
        fi
    done

    # Remove empty ~/.config/git if it exists
    [ -d "$XDG_CONFIG_HOME/git" ] && rmdir "$XDG_CONFIG_HOME/git" 2>/dev/null || true
}

# =============================================================================
# DATA MIGRATION
# =============================================================================

migrate_data() {
    log_info "Migrating data to XDG locations..."

    # Migrate Oh My Zsh
    if [ -d "$HOME/.oh-my-zsh" ] && [ ! -d "$XDG_DATA_HOME/oh-my-zsh" ]; then
        log_info "Moving ~/.oh-my-zsh -> $XDG_DATA_HOME/oh-my-zsh"
        mv "$HOME/.oh-my-zsh" "$XDG_DATA_HOME/oh-my-zsh"
        log_success "Migrated Oh My Zsh"
    fi

    # Migrate asdf
    if [ -d "$HOME/.asdf" ] && [ ! -d "$XDG_DATA_HOME/asdf" ]; then
        log_info "Moving ~/.asdf -> $XDG_DATA_HOME/asdf"
        mv "$HOME/.asdf" "$XDG_DATA_HOME/asdf"
        log_success "Migrated asdf"
    fi

    # Migrate zsh history
    if [ -f "$HOME/.zsh_history" ] && [ ! -f "$XDG_STATE_HOME/zsh/history" ]; then
        log_info "Moving ~/.zsh_history -> $XDG_STATE_HOME/zsh/history"
        mv "$HOME/.zsh_history" "$XDG_STATE_HOME/zsh/history"
        log_success "Migrated zsh history"
    fi

    # Remove legacy starship.toml if it exists alongside the symlinked directory
    if [ -f "$XDG_CONFIG_HOME/starship.toml" ] && [ -d "$XDG_CONFIG_HOME/starship" ]; then
        rm "$XDG_CONFIG_HOME/starship.toml"
        log_success "Removed legacy starship.toml"
    fi
}

# =============================================================================
# HOMEBREW PACKAGES
# =============================================================================

# Homebrew 7 refuses to load formulae/casks from third-party taps until they
# are trusted, and an untrusted tap's dependencies are invisible to cleanup
# (which is how emacs-plus lost its jpeg). Trust the Brewfile's taps up
# front; trusting works before a tap is added.
trust_taps() {
    brew trust --help &>/dev/null || return 0
    local taps
    taps=$(HOMEBREW_NO_AUTO_UPDATE=1 brew bundle list --tap --file="$BREWFILE" 2>/dev/null)
    [ -n "$taps" ] || return 0
    # shellcheck disable=SC2086 # one tap name per word
    brew trust --tap $taps >/dev/null
    log_success "Trusted taps: $(echo $taps)"
}

# Work Macs keep their own package list in Brewfile.work (gitignored, since
# a work Mac can't push here); everything else uses the shared Brewfile.
select_brewfile() {
    BREWFILE="$SCRIPT_DIR/Brewfile"
    if [ "$PROFILE" = work ]; then
        if [ -f "$SCRIPT_DIR/Brewfile.work" ]; then
            BREWFILE="$SCRIPT_DIR/Brewfile.work"
        else
            log_warn "Work profile but no Brewfile.work; using the shared Brewfile"
        fi
    fi
}

install_packages() {
    select_brewfile
    trust_taps
    log_info "Installing Homebrew packages from $(basename "$BREWFILE")..."
    brew bundle install --file="$BREWFILE"
    log_success "Homebrew packages installed"
}

# =============================================================================
# SYMLINK CREATION
# =============================================================================

create_symlink() {
    local source="$1"
    local target="$2"

    if [ -L "$target" ]; then
        log_warn "Symlink already exists: $target (removing and recreating)"
        rm "$target"
    fi

    if [ -e "$target" ]; then
        local backup="${target}.backup.$(date +%Y%m%d_%H%M%S)"
        log_warn "Backing up existing file: $target -> $backup"
        mv "$target" "$backup"
    fi

    # Ensure parent directory exists
    mkdir -p "$(dirname "$target")"

    ln -s "$source" "$target"
    log_success "Created symlink: $target -> $source"
}

setup_symlinks() {
    log_info "Setting up symlinks..."

    # Shell config (directory symlink — contains .zshrc, .zshenv, exports, aliases, functions)
    create_symlink "$SCRIPT_DIR/zsh" "$XDG_CONFIG_HOME/zsh"

    # Git config (directory symlink — contains config and ignore)
    create_symlink "$SCRIPT_DIR/git" "$XDG_CONFIG_HOME/git"

    # Application configs
    create_symlink "$SCRIPT_DIR/alacritty" "$XDG_CONFIG_HOME/alacritty"
    create_symlink "$SCRIPT_DIR/ghostty" "$XDG_CONFIG_HOME/ghostty"
    create_symlink "$SCRIPT_DIR/starship" "$XDG_CONFIG_HOME/starship"
    create_symlink "$SCRIPT_DIR/lazygit" "$XDG_CONFIG_HOME/lazygit"
    create_symlink "$SCRIPT_DIR/mise" "$XDG_CONFIG_HOME/mise"
    create_symlink "$SCRIPT_DIR/tmux" "$XDG_CONFIG_HOME/tmux"
    create_symlink "$SCRIPT_DIR/doom" "$XDG_CONFIG_HOME/doom"
    create_symlink "$SCRIPT_DIR/aerospace" "$XDG_CONFIG_HOME/aerospace"
    create_symlink "$SCRIPT_DIR/sketchybar" "$XDG_CONFIG_HOME/sketchybar"
    create_symlink "$SCRIPT_DIR/cheatsheet" "$XDG_CONFIG_HOME/cheatsheet"

    setup_claude

    log_success "Symlinks configured"
}

# =============================================================================
# CLAUDE CODE SETUP
# =============================================================================

# ~/.config/claude is a real directory (Claude Code keeps its login, history
# and projects there) with ~/.claude linked to it, so GUI apps and the
# Keychain login keep working without CLAUDE_CONFIG_DIR. Only the tracked
# files below are links into the repo.
setup_claude() {
    local claude_dir="$XDG_CONFIG_HOME/claude"

    if [ -d "$HOME/.claude" ] && [ ! -L "$HOME/.claude" ] && [ ! -e "$claude_dir" ]; then
        log_info "Moving ~/.claude -> $claude_dir"
        mv "$HOME/.claude" "$claude_dir"
    fi
    mkdir -p "$claude_dir"
    [ -L "$HOME/.claude" ] || create_symlink "$claude_dir" "$HOME/.claude"

    # Work keeps its own settings.json (managed settings, its own plugins)
    local settings="$claude_dir/settings.json"
    if [ "$PROFILE" = work ]; then
        # An earlier install may have linked it into the repo: keep the content
        # as a plain local file instead.
        if [ -L "$settings" ] && [ "$(readlink "$settings")" = "$SCRIPT_DIR/claude/settings.json" ]; then
            rm "$settings"
            cp "$SCRIPT_DIR/claude/settings.json" "$settings"
            log_success "Replaced the settings.json symlink with a local copy"
        fi
        log_info "Work profile: leaving $settings alone"
    else
        create_symlink "$SCRIPT_DIR/claude/settings.json" "$settings"
    fi
    create_symlink "$SCRIPT_DIR/claude/commands" "$claude_dir/commands"
    create_symlink "$SCRIPT_DIR/claude/awesome-statusline.sh" "$claude_dir/awesome-statusline.sh"
}

# =============================================================================
# OH MY ZSH SETUP
# =============================================================================

setup_oh_my_zsh() {
    log_info "Checking Oh My Zsh..."

    local omz_dir="$XDG_DATA_HOME/oh-my-zsh"

    if [ ! -d "$omz_dir" ]; then
        log_info "Installing Oh My Zsh..."
        ZSH="$omz_dir" sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
    fi

    # Install zsh-autosuggestions
    local ZSH_CUSTOM="${ZSH_CUSTOM:-$omz_dir/custom}"

    if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
        log_info "Installing zsh-autosuggestions..."
        git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
    fi

    # Install zsh-syntax-highlighting
    if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
        log_info "Installing zsh-syntax-highlighting..."
        git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
    fi

    log_success "Oh My Zsh configured"
}

# =============================================================================
# TMUX SETUP
# =============================================================================

setup_tmux() {
    log_info "Setting up oh-my-tmux..."

    local omt_dir="$XDG_DATA_HOME/tmux/oh-my-tmux"

    if [ ! -d "$omt_dir" ]; then
        log_info "Cloning oh-my-tmux..."
        git clone https://github.com/gpakosz/.tmux "$omt_dir"
    fi

    # tmux.conf is oh-my-tmux's own file (gitignored); customizations live in
    # the tracked tmux.conf.local. Plugins are fetched by TPM on first launch.
    ln -sfn "$omt_dir/.tmux.conf" "$SCRIPT_DIR/tmux/tmux.conf"

    log_success "oh-my-tmux configured"
}

# =============================================================================
# MISE SETUP
# =============================================================================

setup_mise() {
    log_info "Checking mise..."
    command -v mise &>/dev/null || brew install mise
    # tools live in mise/config.toml (linked to ~/.config/mise by setup_symlinks)
    mise install
    log_success "mise configured"
}

# =============================================================================
# MACOS DEFAULTS
# =============================================================================

setup_macos() {
    "$SCRIPT_DIR/macos/defaults.sh"
}

# =============================================================================
# DOOM EMACS SETUP
# =============================================================================

setup_doom_emacs() {
    log_info "Checking Doom Emacs..."

    # Install emacs if not present
    if ! command -v emacs &>/dev/null; then
        log_info "Installing Emacs via Homebrew..."
        brew install emacs-plus --with-native-comp
    fi

    if [ ! -d "$HOME/.emacs.d" ]; then
        log_info "Installing Doom Emacs..."
        git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.emacs.d
        ~/.emacs.d/bin/doom install --no-env --no-fonts
    else
        log_info "Syncing Doom Emacs..."
        ~/.emacs.d/bin/doom sync -e
    fi

    log_success "Doom Emacs configured"
}

# =============================================================================
# GIT (per-machine overrides)
# =============================================================================

# git/config includes git/config.local (gitignored). On a work machine it
# replaces the personal email and turns off signing, since the personal
# signing key isn't there.
setup_git_local() {
    [ "$PROFILE" = work ] || return 0
    local local_config="$SCRIPT_DIR/git/config.local"
    if [ -f "$local_config" ]; then
        log_success "git/config.local already exists"
        return 0
    fi

    local email=""
    if [ -t 0 ]; then
        read -rp "Work git email: " email
    fi
    cat > "$local_config" <<EOF
# Work machine overrides for git/config (gitignored, made by install.sh)
[user]
	email = ${email:-SET-YOUR-WORK-EMAIL}
[commit]
	gpgsign = false
[tag]
	gpgsign = false
EOF
    if [ -n "$email" ]; then
        log_success "Created git/config.local for $email"
    else
        log_warn "Created git/config.local: set your work email in $local_config"
    fi
}

# =============================================================================
# SSH SETUP
# =============================================================================

setup_ssh() {
    log_info "Setting up SSH configuration..."

    mkdir -p "$HOME/.ssh"

    # ~/.ssh/config is per-machine and uses key files in ~/.ssh, not the
    # 1Password agent, so it is left alone here.
    [ "$PROFILE" = work ] || [ -f "$HOME/.ssh/id_ed25519_signing" ] || \
        log_warn "No ~/.ssh/id_ed25519_signing: signed git commits will fail until it is copied here"

    # Create allowed_signers file for git commit verification
    local allowed_signers="$HOME/.ssh/allowed_signers"
    if [ ! -f "$allowed_signers" ]; then
        echo "peter@devthe.net ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILzxdtUdffO94cxWHTHSAddrS7mSX/IQajso4lYEFkWO" > "$allowed_signers"
        log_success "Created allowed_signers file"
    else
        log_success "allowed_signers already exists"
    fi

    log_success "SSH configured"
}

# =============================================================================
# MAIN
# =============================================================================

main() {
    echo ""
    echo "=========================================="
    echo "   macOS Dotfiles Installation Script"
    echo "=========================================="
    echo ""

    setup_profile

    case "${1:-all}" in
        packages)
            install_packages
            ;;
        symlinks)
            setup_xdg_dirs
            cleanup_old_symlinks
            setup_symlinks
            setup_zshenv_bootstrap
            ;;
        zsh)
            setup_oh_my_zsh
            ;;
        mise)
            setup_mise
            ;;
        macos)
            setup_macos
            ;;
        tmux)
            setup_tmux
            ;;
        doom)
            setup_doom_emacs
            ;;
        ssh)
            setup_ssh
            ;;
        git)
            setup_git_local
            ;;
        migrate)
            setup_xdg_dirs
            migrate_data
            ;;
        all)
            install_packages
            setup_xdg_dirs
            migrate_data
            setup_oh_my_zsh
            setup_mise
            setup_tmux
            setup_ssh
            cleanup_old_symlinks
            setup_symlinks
            setup_zshenv_bootstrap
            setup_git_local
            setup_doom_emacs
            setup_macos

            echo ""
            log_success "Installation complete!"
            echo ""
            echo "Next steps:"
            echo "  1. Restart your shell: exec zsh"
            echo "  2. Install missing dependencies if any"
            echo ""
            ;;
        *)
            echo "Usage: $0 [packages|symlinks|zsh|mise|macos|tmux|doom|ssh|git|migrate|all]"
            exit 1
            ;;
    esac
}

main "$@"
