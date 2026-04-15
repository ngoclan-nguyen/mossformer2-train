# MossFormer2 Speech Separation — Train trên H100

Train MossFormer2 baseline trên Libri2Mix 8kHz.
Server: 1× H100, 16 CPU, 120 GB RAM, Ubuntu 24.04, CUDA 12.8.

---

## Cấu trúc repo

```
mossformer2-train/
├── setup.sh                    ← cài môi trường (chạy 1 lần)
├── train.sh                    ← khởi động training
├── requirements.txt
├── configs/
│   └── MossFormer2_SS_8K.yaml  ← config chỉnh từ tác giả (chỉ đổi audio_sr)
├── scripts/
│   └── create_scp.py           ← tạo SCP files
├── data/
│   └── scp/                    ← SCP files (tự động tạo)
├── logs/                       ← TensorBoard logs (tự động tạo)
├── checkpoints/                ← model checkpoints (tự động tạo)
└── ClearerVoice-Studio/        ← clone từ tác giả (tự động tạo)
```

---

## Bước 1 — Upload dataset lên server

Từ máy local, rsync Libri2Mix lên server:

```bash
rsync -avz --progress \
    /local/path/to/Libri2Mix/wav8k/ \
    user@server_ip:~/data/Libri2Mix/wav8k/
```

Cấu trúc cần có trên server:
```
~/data/Libri2Mix/wav8k/min/
├── train-100/
│   ├── mix_clean/   ← ~13,900 files
│   ├── s1/
│   └── s2/
├── dev/
│   ├── mix_clean/   ← ~3,000 files
│   ├── s1/
│   └── s2/
└── test/
    ├── mix_clean/   ← ~3,000 files
    ├── s1/
    └── s2/
```

## Bước 2 — Clone repo này lên server

```bash
git clone https://github.com/YOUR_USERNAME/mossformer2-train.git
cd mossformer2-train
```

## Bước 3 — Setup môi trường (chạy 1 lần)

```bash
bash setup.sh
conda activate mossformer2
```

Script này tự động:
- Cài `libsndfile1`, `build-essential` (system packages)
- Tạo conda env `mossformer2` với Python 3.10
- Cài PyTorch 2.4.0 với CUDA 12.4 index (tương thích CUDA 12.8)
- Cài tất cả Python packages
- Clone ClearerVoice-Studio

## Bước 4 — Tạo SCP files

```bash
conda activate mossformer2
python scripts/create_scp.py
```

Kết quả: 9 files trong `data/scp/` — mỗi file ~13,900 dòng cho train set.

## Bước 5 — Chỉnh config (nếu cần)

Mở `configs/MossFormer2_SS_8K.yaml`, kiểm tra đường dẫn:

```yaml
dataset:
  tr_mix: /root/mossformer2-train/data/scp/tr_mix.scp  # ← chỉnh nếu khác
  ...
logging:
  log_dir:  /root/mossformer2-train/logs/...             # ← chỉnh nếu khác
  save_dir: /root/mossformer2-train/checkpoints/...      # ← chỉnh nếu khác
```

## Bước 6 — Train (dùng tmux để không mất khi SSH đứt)

```bash
conda activate mossformer2
tmux new -s train_mossformer2
bash train.sh
# Ctrl+B, D  để detach
```

Resume nếu bị ngắt giữa chừng:
- Tự động: engine đọc checkpoint cuối trong `save_dir/last_checkpoint`
- Chỉ cần chạy lại `bash train.sh`

## Bước 7 — Monitor

```bash
# TensorBoard
tensorboard --logdir logs/ --port 6006 --bind_all

# GPU utilization
watch -n1 nvidia-smi
```

---

## Hyperparameters (theo paper MossFormer2, ICASSP 2024)

| Tham số | Giá trị | Ghi chú |
|---------|---------|---------|
| `audio_sr` | **8000** | Thay đổi duy nhất so với config gốc |
| `batch_size` | 1 | Theo paper |
| `init_learning_rate` | 15e-5 | Theo paper |
| `max_epoch` | 200 | Theo paper |
| `clip_grad_norm` | 5 | Theo paper |
| Loss | SI-SDR + PIT | Theo paper |
| LR schedule | Constant 85 epoch → decay ×0.5 | Theo paper |

---

## Checkpoints

Format: `model.ckpt-{epoch}-{step}.pt`
Mỗi file ~224 MB (weights + Adam optimizer state).

Engine lưu hai pointer files:
- `last_checkpoint` — checkpoint gần nhất
- `last_best_checkpoint` — checkpoint có val loss tốt nhất

---

## Kết quả kỳ vọng (Libri2Mix 8kHz test set)

| Model | Params | SI-SDRi (paper) |
|-------|--------|----------------|
| MossFormer2 | 55.7M | 21.7 dB |

Số của nhóm sau khi train: **— (cập nhật sau)**

---

## Tham khảo

```bibtex
@inproceedings{zhao2024mossformer2,
  title={MossFormer2: Combining Transformer and RNN-Free Recurrent Network
         for Enhanced Time-Domain Monaural Speech Separation},
  author={Zhao, Shengkui and Ma, Yukun and Ni, Chongjia and Zhang, Chong
          and Wang, Hao and Nguyen, Trung Hieu and Zhou, Kun and Yip, Jiaqi
          and Ng, Dianwen and Ma, Bin},
  booktitle={ICASSP},
  year={2024}
}
```
