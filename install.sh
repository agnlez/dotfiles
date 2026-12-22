#!/bin/bash
set -euo pipefail

if [ "$(uname -s)" != "Darwin" ]; then
  printf "\033[1;31m✗\033[0m install.sh is macOS-only. On Windows, run install.ps1 from PowerShell.\n" >&2
  exit 1
fi

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

info() { printf "\033[1;34m→\033[0m %s\n" "$1"; }
success() { printf "\033[1;32m✓\033[0m %s\n" "$1"; }
warn() { printf "\033[1;33m!\033[0m %s\n" "$1"; }

link_file() {
  local src="$1" dst="$2"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    return
  fi

  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
    success "Updated symlink: $dst → $src"
  elif [ -e "$dst" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/$(basename "$dst")"
    warn "Backed up $dst → $BACKUP_DIR/$(basename "$dst")"
    ln -s "$src" "$dst"
    success "Linked: $dst → $src"
  else
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    success "Linked: $dst → $src"
  fi
}

# Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install
  echo "Press any key after installation completes."
  read -rn 1
fi

# Homebrew
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Packages
# A failed package shouldn't leave the machine without its shell and git config.
info "Installing Homebrew packages..."
brew_ok=true
brew bundle --file="$DOTFILES/homebrew/Brewfile" || brew_ok=false

# Node (version pinned in .node-version)
if command -v fnm &>/dev/null; then
  info "Installing Node via fnm..."
  (cd "$DOTFILES" && fnm install && fnm default "$(cat .node-version)")
else
  warn "fnm not installed, skipping Node."
fi

# Claude Code (native installer — self-contained, auto-updating)
if ! command -v claude &>/dev/null; then
  info "Installing Claude Code (native)..."
  curl -fsSL https://claude.ai/install.sh | bash
fi

# Directories
mkdir -p "$HOME/dev"

# Symlinks
info "Linking config files..."

# zsh
link_file "$DOTFILES/zsh/.zshenv" "$HOME/.zshenv"
mkdir -p "$HOME/.config/zsh"
link_file "$DOTFILES/zsh/.zprofile" "$HOME/.config/zsh/.zprofile"
link_file "$DOTFILES/zsh/.zshrc" "$HOME/.config/zsh/.zshrc"
link_file "$DOTFILES/zsh/aliases.zsh" "$HOME/.config/zsh/aliases.zsh"

# git
link_file "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"
link_file "$DOTFILES/git/.gitconfig.macos" "$HOME/.gitconfig.os"
link_file "$DOTFILES/git/.gitignore_global" "$HOME/.gitignore"
if [ ! -e "$HOME/.gitconfig.local" ]; then
  cp "$DOTFILES/git/.gitconfig.local.example" "$HOME/.gitconfig.local"
  success "Created $HOME/.gitconfig.local from template"
fi

# starship
mkdir -p "$HOME/.config"
link_file "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"

# ghostty
mkdir -p "$HOME/Library/Application Support/com.mitchellh.ghostty"
link_file "$DOTFILES/ghostty/config" "$HOME/Library/Application Support/com.mitchellh.ghostty/config"

# atuin
mkdir -p "$HOME/.config/atuin"
link_file "$DOTFILES/atuin/config.toml" "$HOME/.config/atuin/config.toml"

# user scripts (bin/)
mkdir -p "$HOME/.local/bin"
for script in "$DOTFILES"/bin/*; do
  [ -f "$script" ] || continue
  link_file "$script" "$HOME/.local/bin/$(basename "$script")"
done

# editorconfig
link_file "$DOTFILES/.editorconfig" "$HOME/.editorconfig"

# claude code
link_file "$DOTFILES/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
link_file "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"
link_file "$DOTFILES/claude/statusline.sh" "$HOME/.claude/statusline.sh"
link_file "$DOTFILES/claude/rules" "$HOME/.claude/rules"
link_file "$DOTFILES/claude/skills" "$HOME/.claude/skills"
link_file "$DOTFILES/claude/templates" "$HOME/.claude/templates"

# User-scope MCP servers live in ~/.claude.json, which is runtime state and
# can't be linked, so they're registered through the CLI instead.
mcp_ok=true
if command -v claude &>/dev/null; then
  info "Registering Claude Code MCP servers..."
  while IFS= read -r name; do
    config="$(jq -c --arg name "$name" --arg home "$HOME" \
      '.[$name] | walk(if type == "string" then gsub("\\$\\{HOME\\}"; $home) else . end)' \
      "$DOTFILES/claude/mcp-servers.json")"
    claude mcp remove -s user "$name" &>/dev/null || true
    if claude mcp add-json -s user "$name" "$config" >/dev/null; then
      success "MCP server: $name"
    else
      mcp_ok=false
    fi
  done < <(jq -r 'keys[]' "$DOTFILES/claude/mcp-servers.json")
else
  mcp_ok=false
  warn "claude isn't on PATH yet, skipping MCP servers."
fi

# Third-party skills are pinned in skills-lock.json instead of tracked. The
# skills CLI only restores project lockfiles, so the home directory acts as the
# project: its .agents/skills and .claude/skills are the global ones.
link_file "$DOTFILES/claude/skills-lock.json" "$HOME/skills-lock.json"
skills_ok=true
if ! command -v npx &>/dev/null && command -v fnm &>/dev/null; then
  eval "$(fnm env --shell bash)"
fi
if command -v npx &>/dev/null; then
  info "Installing Claude Code skills..."
  (cd "$HOME" && npx -y skills install -a claude-code --frozen-lockfile) || skills_ok=false
else
  skills_ok=false
  warn "npx isn't on PATH yet, skipping skills."
fi

# The skills CLI's relative links break because ~/.claude/skills points into
# this repo. Tracked skills of the same name are left alone.
for skill in "$HOME"/.agents/skills/*/; do
  skill="${skill%/}"
  [ -f "$skill/SKILL.md" ] || continue
  dst="$HOME/.claude/skills/$(basename "$skill")"
  [ -e "$dst" ] && [ ! -L "$dst" ] && continue
  link_file "$skill" "$dst"
done

echo ""
success "Done! Open a new terminal to load the updated config."
echo ""
$brew_ok || warn "brew bundle failed: fix the errors above and rerun ./install.sh."
$mcp_ok || warn "Some MCP servers weren't registered: fix the errors above and rerun ./install.sh."
$skills_ok || warn "Some skills weren't installed: fix the errors above and rerun ./install.sh."
warn "Edit ~/.gitconfig.local with your git identity and signing key."
warn "Commits are signed: set up the 1Password SSH agent and ~/.config/git/allowed_signers before committing."
