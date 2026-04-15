#!/usr/bin/env python3
"""
create_scp.py — Tạo SCP files cho MossFormer2 Speech Separation

Format mỗi dòng (đúng với dataloader load_type=one_input_multi_outputs):
  /path/mix.wav /path/s1.wav /path/s2.wav
"""
import os, glob, argparse

parser = argparse.ArgumentParser()
parser.add_argument('--libri_root', default=os.path.expanduser('~/data/Libri2Mix/wav16k/min'))
parser.add_argument('--scp_dir',    default=os.path.join(os.path.dirname(__file__), '..', 'data', 'scp'))
args = parser.parse_args()

LIBRI_ROOT = os.path.abspath(args.libri_root)
SCP_DIR    = os.path.abspath(args.scp_dir)
os.makedirs(SCP_DIR, exist_ok=True)

print(f"LIBRI_ROOT : {LIBRI_ROOT}")
print(f"SCP_DIR    : {SCP_DIR}")
print()

def make_scp(libri_root, split, out_file):
    mix_dir = os.path.join(libri_root, split, 'mix_clean')
    s1_dir  = os.path.join(libri_root, split, 's1')
    s2_dir  = os.path.join(libri_root, split, 's2')
    mix_files = sorted(glob.glob(os.path.join(mix_dir, '*.wav')))
    assert mix_files, f"Không tìm thấy WAV trong {mix_dir}"
    with open(out_file, 'w') as f:
        for mix in mix_files:
            fname = os.path.basename(mix)
            s1 = os.path.join(s1_dir, fname)
            s2 = os.path.join(s2_dir, fname)
            assert os.path.isfile(s1) and os.path.isfile(s2), f"Thiếu {fname}"
            f.write(f"{os.path.abspath(mix)} {os.path.abspath(s1)} {os.path.abspath(s2)}\n")
    print(f"  {os.path.basename(out_file):30s}: {len(mix_files):,} dòng")
    return out_file

print("Tạo SCP files...")
make_scp(LIBRI_ROOT, 'train-100', os.path.join(SCP_DIR, 'tr_libri2mix_16k.scp'))
make_scp(LIBRI_ROOT, 'dev',       os.path.join(SCP_DIR, 'cv_libri2mix_16k.scp'))
make_scp(LIBRI_ROOT, 'test',      os.path.join(SCP_DIR, 'tt_libri2mix_16k.scp'))

# Verify
n = len(open(os.path.join(SCP_DIR, 'tr_libri2mix_16k.scp')).readlines())
print(f"\n✓ Xong! train={n:,} mixtures")
print(f"Dòng mẫu:")
print(" ", open(os.path.join(SCP_DIR, 'tr_libri2mix_16k.scp')).readline().strip())