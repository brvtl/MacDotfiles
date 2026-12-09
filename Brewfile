require "socket"

# ghastly is an SSH-only Mac: no VPN client, Tailscale as the headless daemon
# rather than the app, and no Command Line Tools update, so nothing that has to
# build from source (Stripe CLI, emacs-plus).
ghastly = Socket.gethostname.split(".").first == "ghastly"

# Profile: "work" installs only the dev/terminal tooling and skips personal apps
# and personal-project tools (marked `unless work`). Set per machine with
# `DOTFILES_PROFILE=work ./install.sh`, which saves it to ~/.config/dotfiles/profile.
# Read from that file, not the environment: brew drops non-HOMEBREW_ variables.
profile_file = File.expand_path("~/.config/dotfiles/profile")
work = File.exist?(profile_file) && File.read(profile_file).strip == "work"

tap "bitwise-media-group/tap" unless work
tap "d12frosted/emacs-plus"
tap "felixkratz/formulae" unless ghastly || work
tap "nikitabobko/tap" unless ghastly || work
tap "stripe/stripe-cli" unless work
# Official Amazon AWS command-line interface
brew "awscli"
# Formatting tools for C, C++, Obj-C, Java, JavaScript, TypeScript
brew "clang-format"
# GNU File, Shell, and Text utilities
brew "coreutils"
# YAML Parser
brew "libyaml"
# Easiest way to build and release mobile apps
brew "fastlane" unless work
# Simple, fast and user-friendly alternative to find
brew "fd"
# Play, record, convert, and stream select audio and video codecs
brew "ffmpeg"
# Command-line fuzzy finder written in Go
brew "fzf"
# GitHub command-line tool
brew "gh"
# Kubernetes package manager
brew "helm"
# Simple terminal UI for git commands
brew "lazygit"
# Polyglot runtime manager (asdf rust clone)
brew "mise"
# Lightweight PDF and XPS viewer
brew "mupdf" unless work
# Development kit for the Java programming language
brew "openjdk"
# Your Gateway to Embedded Software Development Excellence
brew "platformio" unless work
# PDF rendering library (based on the xpdf-3.0 code base)
brew "poppler" unless work
# Object-relational database system
brew "postgresql@16", link: true
# GNU Emacs for Doom (doom/), native compilation
brew "d12frosted/emacs-plus/emacs-plus@30" unless ghastly
# Cross-shell prompt for astronauts
brew "starship"
# Tailscale daemon only (ghastly runs it as a service; it carries our SSH)
brew "tailscale" if ghastly
# Command-line tool for Stripe
brew "stripe/stripe-cli/stripe" unless ghastly || work
# Multi-modal AI tool to extract and summarize content
brew "summarize" unless work
# Window borders for the focused window (JankyBorders, started by AeroSpace)
brew "felixkratz/formulae/borders" unless ghastly || work
# Status bar with workspaces and clock (config: sketchybar/, started by AeroSpace)
brew "felixkratz/formulae/sketchybar" unless ghastly || work
# Terminal multiplexer
brew "tmux"
# Extract RAR, 7z, zip and other archives (`unar file.rar`)
brew "unar"
# Generate your Xcode project from a spec file and your folder structure
brew "xcodegen" unless work
# Password manager that keeps all passwords secure behind one password
cask "1password" unless work
# i3-style tiling window manager (config: aerospace/aerospace.toml)
cask "nikitabobko/tap/aerospace" unless ghastly || work
# Chromium based browser
cask "arc" unless work
# 3D model slicing software for 3D printers, maintained by Bambu Lab
cask "bambu-studio" unless work
# OpenAI's official ChatGPT desktop app
cask "chatgpt" unless work
# Anthropic's official Claude AI desktop app
cask "claude"
# Terminal-based AI coding assistant
cask "claude-code"
# OpenAI's coding agent that runs in your terminal
cask "codex"
# Voice and text chat software
cask "discord" unless work
# App to build and share containerised applications and microservices
cask "docker-desktop"
# VPN client for secure and private internet access
cask "expressvpn" unless ghastly || work
cask "font-fira-code-nerd-font"
# Fast, native terminal emulator (ghostty/ config)
cask "ghostty"
# Set of tools to manage resources and applications hosted on Google Cloud
cask "gcloud-cli"
# Web browser
cask "google-chrome"
# AI-first web browser from The Browser Company
cask "thebrowsercompany-dia" unless work
# AI teammates that work across your apps and tools
cask "grok-bot" unless work
# Extensible coding agent for the terminal
cask "grok-build" unless work
# Terminal emulator as alternative to Apple's Terminal app
cask "iterm2"
# Reverse proxy, secure introspectable tunnels to localhost
cask "ngrok"
cask "patchy" unless work
# Control your tools with a few keystrokes
cask "raycast"
# Instant messaging application focusing on security
cask "signal" unless work
# Team communication and collaboration software
cask "slack"
# Music streaming service
cask "spotify" unless work
# Text editor for code, markup and prose
cask "sublime-text"
# Mesh VPN based on WireGuard
cask "tailscale-app" unless ghastly || work
# Messaging app with a focus on speed and security
cask "telegram" unless work
# Open-source BitTorrent client
cask "transmission" unless work
# Native desktop client for WhatsApp
cask "whatsapp" unless work
npm "@colbymchenry/codegraph" unless work
npm "corepack"
npm "firebase-tools" unless work
npm "pnpm"
npm "vercel" unless work
