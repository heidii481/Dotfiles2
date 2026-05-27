#!/bin/bash
# Exit immediately if a command exits with a non-zero status
set -e

echo "🚀 Starting system setup..."

# 1. Update system and install packages
echo "📦 Installing base packages..."
sudo apt update && sudo apt upgrade -y

PACKAGES=(
    "curl"
    "fastfetch"
    "btop"
    "ffmpeg"
    "zsh"
    "vim"
    "tmux"
    "eza"
    "python3"
    "python3-pip"
    "python3-venv"
    "pipx"
)

sudo apt install -y "${PACKAGES[@]}"

# 2. Install yt-dlp
LOCAL_BIN_DIR="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN_DIR"

if [ ! -f "$LOCAL_BIN_DIR/yt-dlp" ]; then
    echo "🎥 Downloading latest yt-dlp..."
    curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o "$LOCAL_BIN_DIR/yt-dlp"
    chmod a+rx "$LOCAL_BIN_DIR/yt-dlp"
    echo "✅ yt-dlp installed successfully!"
else
    echo "✅ yt-dlp is already installed. (Update with 'yt-dlp -U')"
fi

# 3. Clone dotfiles repository
DOTFILES_DIR="$HOME/DOTFILES"
REPO_URL="https://github.com/FrameBard/Dotfiles2.git"

if [ -d "$DOTFILES_DIR" ]; then
    echo "📂 Updating dotfiles..."
    cd "$DOTFILES_DIR"
    git pull origin main || true
else
    echo "📥 Cloning dotfiles..."
    git clone "$REPO_URL" "$DOTFILES_DIR"
fi

# 4. Install Oh My Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "🌈 Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo "✅ Oh My Zsh is already installed."
fi

ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

# 5. Install Zsh plugins
echo "🔌 Installing Zsh plugins..."

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    echo "   Downloading zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
else
    echo "   ✅ zsh-autosuggestions already installed."
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    echo "   Downloading zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
else
    echo "   ✅ zsh-syntax-highlighting already installed."
fi

# 6. Install Powerlevel10k
P10K_DIR="$ZSH_CUSTOM/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
    echo "🌟 Installing Powerlevel10k theme..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
else
    echo "✅ Powerlevel10k already installed."
fi

# 7. Create symbolic links
echo "🔗 Creating symbolic links..."

create_symlink() {
    local source_file="$1"
    local target_file="$2"
    
    if [ -e "$target_file" ] && [ ! -L "$target_file" ]; then
        echo "   Backing up $target_file -> ${target_file}.backup"
        mv "$target_file" "${target_file}.backup"
    fi
    
    ln -sf "$source_file" "$target_file"
    echo "   ✅ Symlink created: $target_file"
}

create_symlink "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
create_symlink "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh"

# 8. Change default shell to Zsh
if [ "$SHELL" != "$(which zsh)" ]; then
    echo "🔄 Changing default shell to Zsh..."
    chsh -s "$(which zsh)"
fi

echo "✅ Setup completed successfully!"
echo "⚠️  IMPORTANT: Close and reopen your terminal (or log out and back in) for Zsh to become the default shell."
