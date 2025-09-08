#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

# --- Environment Setup ---
echo "Setting up Python virtual environment..."
if ! command -v uv &> /dev/null; then
    echo "uv could not be found, installing it now..."
    python3 -m pip install uv
fi
uv venv
source .venv/bin/activate

# --- Dependency Installation ---
echo "Installing dependencies..."
if [ -f "requirements.txt" ]; then
    echo "Installing base requirements..."
    uv pip install -r requirements.txt
fi
if [ -d "custom_nodes" ]; then
    echo "Installing custom node requirements..."
    find custom_nodes -type f -name "requirements.txt" | while read -r req_file; do
        if [ -s "$req_file" ]; then
            uv pip install -r "$req_file"
        fi
    done
fi

# --- Model Downloading ---
echo "Downloading models..."

download_models() {
    local model_type=$1
    local target_folder=$2
    local url_file="${model_type}.txt"
    local target_dir="models/${target_folder}"

    if [ -f "$url_file" ]; then
        echo "--- Downloading $model_type models ---"
        mkdir -p "$target_dir"
        
        grep -v -e '^$' -e '^#' "$url_file" | wget --input-file=- --directory-prefix="$target_dir" --continue --quiet
        
        echo "Finished downloading $model_type models."
    else
        echo "No $url_file found, skipping."
    fi
}

download_models "checkpoints" "checkpoints"
download_models "loras" "loras"
download_models "vaes" "vae"
download_models "controlnet" "controlnet"
download_models "upscale_models" "upscale_models"

# --- Tooling Setup ---
echo "Setting up additional tools..."

# --- Install Neovim ---
if ! command -v nvim &> /dev/null
then
    echo "Installing Neovim..."
    sudo apt-get update
    sudo apt-get install -y neovim
    echo "Neovim installed."
else
    echo "Neovim is already installed."
fi

# --- Install Gemini CLI ---
if ! command -v npm &> /dev/null
then
    echo "Warning: npm is not installed. Cannot install Gemini CLI."
    echo "Please install Node.js and npm to enable Gemini CLI installation."
else
    echo "Installing Gemini CLI..."
    npm install -g @google/gemini-cli
    echo "Gemini CLI installed. You can now use the 'gemini' command."
fi

# --- Finalization ---
echo "----------------------------------------"
echo "Installation and setup complete!"

echo "To run ComfyUI:"
echo "1. Activate the virtual environment: source .venv/bin/activate"
echo "2. Run the application: python main.py"
echo "----------------------------------------"
