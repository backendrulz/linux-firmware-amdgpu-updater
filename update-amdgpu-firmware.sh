#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

WORK_DIR="/tmp/amdgpu_firmware_update"

echo "==> [1/4] Preparing temporary directory..."
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

echo "==> [2/4] Downloading latest AMD GPU firmware from official repository..."
if [ -d ".git" ]; then
    echo "    -> Repository already exists. Updating (git pull)..."
    git pull origin main -q
else
    echo "    -> Initializing repository via sparse-checkout..."
    echo "       (This process may take several minutes depending on your connection. Please wait...)"
    git init -q
    git remote add origin https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
    git config core.sparseCheckout true
    echo "amdgpu/*" >> .git/info/sparse-checkout
    git pull --depth=1 origin main > /tmp/git_pull.log 2>&1 &
    pull_pid=$!
    
    spin='-\|/'
    i=0
    while kill -0 $pull_pid 2>/dev/null; do
        i=$(( (i+1) %4 ))
        printf "\r\033[K       [%c] Downloading firmware..." "${spin:$i:1}"
        sleep 0.15
    done
    
    wait $pull_pid
    exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        printf "\r\033[K       [✓] Downloading firmware completed!\n"
        rm -f /tmp/git_pull.log
    else
        printf "\r\033[K       [✗] Error downloading firmware! Details:\n"
        cat /tmp/git_pull.log
        rm -f /tmp/git_pull.log
        exit $exit_code
    fi
fi

echo "==> [3/4] Installing firmware to /lib/firmware/amdgpu/ (requires sudo privileges)..."
sudo cp -v amdgpu/*.bin /lib/firmware/amdgpu/

echo "==> [4/4] Updating initramfs to apply the new firmware..."
sudo update-initramfs -u

echo "==> [5/5] Cleaning up..."
cd - > /dev/null

# Ask user if they want to keep the downloaded files
set +e # Temporarily disable exit on error for the prompt
read -p "Do you want to delete the temporary downloaded files? (Keeping them makes future updates faster) [y/N]: " delete_tmp
set -e # Re-enable exit on error

if [[ "$delete_tmp" =~ ^[Yy]$ ]]; then
    echo "    -> Deleting temporary directory: $WORK_DIR"
    rm -rf "$WORK_DIR"
else
    echo "    -> Keeping temporary directory for faster future updates."
fi

echo "==> Success! AMD GPU firmware updated successfully."
