#!/bin/bash
# train.sh — Khởi động train MossFormer2 Speech Separation
# Chạy từ thư mục gốc của repo này: bash train.sh

set -e

# ── Paths ─────────────────────────────────────────────────────────────────────
REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
CLEARVOICE_ROOT="${REPO_ROOT}/ClearerVoice-Studio"
TRAIN_DIR="${CLEARVOICE_ROOT}/train/speech_separation"
CONFIG="${REPO_ROOT}/configs/MossFormer2_SS_8K.yaml"

# ── Checks ────────────────────────────────────────────────────────────────────
if [ ! -d "$CLEARVOICE_ROOT" ]; then
    echo "ERROR: ClearerVoice-Studio chưa được clone."
    echo "  Chạy: bash setup.sh"
    exit 1
fi

if [ ! -f "$CONFIG" ]; then
    echo "ERROR: Config không tồn tại: $CONFIG"
    exit 1
fi

if [ ! -f "${REPO_ROOT}/data/scp/tr_mix.scp" ]; then
    echo "ERROR: SCP files chưa được tạo."
    echo "  Chạy: python scripts/create_scp.py"
    exit 1
fi

# ── Verify GPU ────────────────────────────────────────────────────────────────
python -c "
import torch
assert torch.cuda.is_available(), 'CUDA không khả dụng!'
print(f'GPU: {torch.cuda.get_device_name(0)}')
print(f'VRAM: {torch.cuda.get_device_properties(0).total_memory / 1024**3:.1f} GB')
"

# ── Train ─────────────────────────────────────────────────────────────────────
echo ""
echo "Starting MossFormer2 training..."
echo "  Config  : $CONFIG"
echo "  Log dir : $(grep log_dir $CONFIG | awk '{print $2}')"
echo "  Ckpt dir: $(grep save_dir $CONFIG | awk '{print $2}')"
echo ""

cd "$TRAIN_DIR"
python train.py --config "$CONFIG"
