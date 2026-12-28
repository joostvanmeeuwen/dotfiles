#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/helpers.sh"

DOTFILES_DIR="$HOME/.dotfiles"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

link_dotfile() {
  local source_file="$DOTFILES_DIR/$1"
  local target_link="$HOME/$2"
  local target_dir

  target_dir=$(dirname "$target_link")

  if [ ! -e "$source_file" ]; then
    error "Source file '$source_file' not found. Skipping."
    return 1
  fi

  if [ ! -d "$target_dir" ]; then
    info "Creating target directory '$target_dir'."
    mkdir -p "$target_dir"
  fi

  if [ -e "$target_link" ] || [ -L "$target_link" ]; then
    if [ -L "$target_link" ] && [ "$(readlink "$target_link")" = "$source_file" ]; then
      info "Link '$target_link' already exists and points correctly."
      return 0
    else
      if [ ! -d "$BACKUP_DIR" ]; then
        info "Creating backup directory '$BACKUP_DIR'."
        mkdir -p "$BACKUP_DIR"
      fi
      warn "'$target_link' already exists. Backing up to '$BACKUP_DIR/$(basename "$target_link")'."
      mv -f "$target_link" "$BACKUP_DIR/"
    fi
  fi

  info "'$source_file' -> '$target_link'"
  ln -s "$source_file" "$target_link"
}

detect_os
info "Starting dotfile linking process..."

link_dotfile ".zshrc" ".zshrc"
link_dotfile ".tmux.conf" ".tmux.conf"
link_dotfile ".gitconfig" ".gitconfig"
link_dotfile ".config/git/allowed_signers" ".config/git/allowed_signers"
link_dotfile ".vimrc" ".vimrc"
link_dotfile ".config/starship.toml" ".config/starship.toml"
link_dotfile ".aliases" ".aliases"
link_dotfile ".vim" ".vim"
link_dotfile "nvim" ".config/nvim"
if [[ "$OS" != "macos" ]]; then
  link_dotfile ".config/systemd/user/gcr-ssh-agent.service" ".config/systemd/user/gcr-ssh-agent.service"
  link_dotfile ".config/systemd/user/gcr-ssh-agent.socket" ".config/systemd/user/gcr-ssh-agent.socket"
  link_dotfile ".config/environment.d/bitwarden-ssh.conf" ".config/environment.d/bitwarden-ssh.conf"
  link_dotfile ".local/share/org.gnome.Ptyxis/palettes/catppuccin-mocha-readable.palette" ".local/share/org.gnome.Ptyxis/palettes/catppuccin-mocha-readable.palette"

  if command -v gsettings >/dev/null && gsettings list-schemas | grep -qx org.gnome.Ptyxis; then
    ptyxis_profile=$(gsettings get org.gnome.Ptyxis default-profile-uuid | tr -d "'")
    gsettings set "org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/${ptyxis_profile}/" \
      palette 'catppuccin-mocha-readable'
    info "Ptyxis palette set to catppuccin-mocha-readable"
  fi
fi
link_dotfile ".config/ghostty/config" ".config/ghostty/config"
if [[ "$OS" != "macos" ]]; then
  link_dotfile ".config/ghostty/os/linux.conf" ".config/ghostty/os.conf"
fi
link_dotfile ".config/herdr/config.toml" ".config/herdr/config.toml"

info "Linking process finished!"
if [ -d "$BACKUP_DIR" ]; then
  info "Backups of overwritten files (if any) are in: $BACKUP_DIR"
else
  info "No existing files needed backing up."
fi

exit 0
