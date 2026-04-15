#!/bin/bash
# setup.sh — Cài môi trường train MossFormer2 trên H100 CUDA 12.8 Ubuntu 24.04
# Chạy 1 lần sau khi SSH vào server: bash setup.sh
# Sau đó: conda activate mossformer2 && jupyter notebook

set -e

WORK_DIR="$(cd "$(dirname "$0")" && pwd)"
CVS_DIR="$WORK_DIR/ClearerVoice-Studio"
TRAIN_SS="$CVS_DIR/train/speech_separation"

echo "========================================"
echo " MossFormer2 Training Setup"
echo " WORK_DIR: $WORK_DIR"
echo "========================================"

# ── 1. System packages ────────────────────────────────────────────────────────
echo "[1/4] System packages..."
apt-get update -qq
apt-get install -y -qq libsndfile1 build-essential git wget tmux htop

# ── 2. Conda environment + PyTorch ───────────────────────────────────────────
echo "[2/4] Conda environment..."
conda create -n mossformer2 python=3.10 -y

# conda activate không work trong bash script — dùng conda run
echo "[3/4] PyTorch + packages..."
conda run -n mossformer2 pip install \
    torch==2.4.0 torchaudio==2.4.0 \
    --index-url https://download.pytorch.org/whl/cu124 \
    --quiet

conda run -n mossformer2 pip install \
    -r "$WORK_DIR/requirements.txt" \
    --quiet

# Verify
conda run -n mossformer2 python -c "
import torch
print(f'PyTorch : {torch.__version__}')
print(f'CUDA    : {torch.version.cuda}')
print(f'GPU     : {torch.cuda.get_device_name(0)}')
"

# ── 4. Sparse clone ClearerVoice-Studio ──────────────────────────────────────
echo "[4/4] Sparse clone ClearerVoice-Studio..."
if [ ! -d "$TRAIN_SS" ]; then
    mkdir -p "$CVS_DIR"
    cd "$CVS_DIR"
    git init
    git remote add origin https://github.com/modelscope/ClearerVoice-Studio.git
    git sparse-checkout init --cone
    git sparse-checkout set train/speech_separation
    git pull origin main --depth=1
    cd "$WORK_DIR"
    echo "✓ Sparse clone xong"
else
    echo "✓ Đã có sẵn"
fi

echo ""
echo "✓ Setup xong!"
echo ""
echo "Tiếp theo:"
echo "  conda activate mossformer2"
echo "  jupyter notebook mossformer2_train.ipynb"