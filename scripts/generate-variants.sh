#!/usr/bin/env bash
set -euo pipefail

# Generate all llama.cpp variant wrapper files.
# Each file is 3 lines: comment, function arg, import call.
#
# Variant matrix (102 total):
#   CUDA:   88 variants (SM61–SM120 × ISA × CUDA 12.9/12.8)
#   CPU:     7 variants (5 x86_64 + 2 aarch64, OpenBLAS)
#   Vulkan:  7 variants (5 x86_64 + 2 aarch64)

PKGS_DIR="$(cd "$(dirname "$0")/../.flox/pkgs" && pwd)"

# Clean existing variant files
rm -f "$PKGS_DIR"/llamacpp-*.nix

# ── GPU metadata ──────────────────────────────────────────────────────
declare -A SM_CAPABILITY=(
  [61]="6.1" [75]="7.5" [80]="8.0" [86]="8.6" [89]="8.9"
  [90]="9.0" [100]="10.0" [103]="10.3" [120]="12.0"
)
declare -A SM_ARCH_NAME=(
  [61]="Pascal" [75]="Turing" [80]="Ampere" [86]="Ampere"
  [89]="Ada Lovelace" [90]="Hopper" [100]="Blackwell"
  [103]="Blackwell Ultra" [120]="Vera Rubin"
)
declare -A SM_GPU_NAMES=(
  [61]="P40, GTX 1080 Ti" [75]="T4, RTX 2080 Ti" [80]="A100, A30"
  [86]="A40, RTX 3090" [89]="L40, RTX 4090" [90]="H100, H200, L40S"
  [100]="B200, GB200" [103]="B300, GB300" [120]="R100"
)
declare -A SM_AARCH64_GPU_NAMES=(
  [90]="GH200" [100]="GB200" [103]="GB300"
)

# ── ISA display names ─────────────────────────────────────────────────
declare -A ISA_DISPLAY=(
  [avx]="AVX" [avx2]="AVX2" [avx512]="AVX-512"
  [avx512bf16]="AVX-512 BF16" [avx512vnni]="AVX-512 VNNI"
  [armv8_2]="ARMv8.2" [armv9]="ARMv9"
)

# ── CUDA metadata ────────────────────────────────────────────────────
declare -A CUDA_DRIVER=( [12_9]="560" [12_8]="550" )
declare -A CUDA_DISPLAY=( [12_9]="12.9" [12_8]="12.8" )

# ── ISA lists ─────────────────────────────────────────────────────────
X86_ISAS=(avx avx2 avx512 avx512bf16 avx512vnni)
SM61_ISAS=(avx avx2)
AARCH64_ISAS=(armv8_2 armv9)

# SM architectures with aarch64 support and their ISAs
declare -A SM_AARCH64_ISAS=(
  [90]="armv8_2 armv9"
  [100]="armv8_2 armv9"
  [103]="armv9"
)

# CUDA version constraints
CUDA_VERSIONS=(12_9 12_8)
SM103_CUDA_VERSIONS=(12_9)

ALL_SMS=(61 75 80 86 89 90 100 103 120)

count=0

# ── Generate CUDA variants ────────────────────────────────────────────
for sm in "${ALL_SMS[@]}"; do
  # Determine allowed CUDA versions
  if [[ "$sm" == "103" ]]; then
    cuda_versions=("${SM103_CUDA_VERSIONS[@]}")
  else
    cuda_versions=("${CUDA_VERSIONS[@]}")
  fi

  for cuda_ver in "${cuda_versions[@]}"; do
    # x86_64 ISAs (SM61 restricted to avx/avx2)
    if [[ "$sm" == "61" ]]; then
      isas=("${SM61_ISAS[@]}")
    else
      isas=("${X86_ISAS[@]}")
    fi

    for isa in "${isas[@]}"; do
      file="$PKGS_DIR/llamacpp-cuda${cuda_ver}-sm${sm}-${isa}.nix"
      cat > "$file" << EOF
# llama.cpp for NVIDIA ${SM_GPU_NAMES[$sm]} (SM${sm}) — ${ISA_DISPLAY[$isa]} — CUDA ${CUDA_DISPLAY[$cuda_ver]} (driver ${CUDA_DRIVER[$cuda_ver]}+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "${sm}"; isa = "${isa}"; cudaVersion = "${cuda_ver}"; }
EOF
      count=$((count + 1))
    done

    # aarch64 ISAs (only for SMs with ARM support)
    if [[ -n "${SM_AARCH64_ISAS[$sm]:-}" ]]; then
      read -ra arm_isas <<< "${SM_AARCH64_ISAS[$sm]}"
      gpu_names="${SM_AARCH64_GPU_NAMES[$sm]}"

      for isa in "${arm_isas[@]}"; do
        file="$PKGS_DIR/llamacpp-cuda${cuda_ver}-sm${sm}-${isa}.nix"
        cat > "$file" << EOF
# llama.cpp for NVIDIA ${gpu_names} (SM${sm}) — ${ISA_DISPLAY[$isa]} — CUDA ${CUDA_DISPLAY[$cuda_ver]} (driver ${CUDA_DRIVER[$cuda_ver]}+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "${sm}"; isa = "${isa}"; cudaVersion = "${cuda_ver}"; }
EOF
        count=$((count + 1))
      done
    fi
  done
done

# ── Generate CPU variants ─────────────────────────────────────────────
for isa in "${X86_ISAS[@]}"; do
  file="$PKGS_DIR/llamacpp-cpu-${isa}.nix"
  cat > "$file" << EOF
# llama.cpp CPU-only with OpenBLAS — ${ISA_DISPLAY[$isa]} (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "${isa}"; }
EOF
  count=$((count + 1))
done

for isa in "${AARCH64_ISAS[@]}"; do
  file="$PKGS_DIR/llamacpp-cpu-${isa}.nix"
  cat > "$file" << EOF
# llama.cpp CPU-only with OpenBLAS — ${ISA_DISPLAY[$isa]} (aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "${isa}"; }
EOF
  count=$((count + 1))
done

# ── Generate Vulkan variants ──────────────────────────────────────────
for isa in "${X86_ISAS[@]}"; do
  file="$PKGS_DIR/llamacpp-vulkan-${isa}.nix"
  cat > "$file" << EOF
# llama.cpp with Vulkan GPU acceleration — ${ISA_DISPLAY[$isa]} (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "${isa}"; }
EOF
  count=$((count + 1))
done

for isa in "${AARCH64_ISAS[@]}"; do
  file="$PKGS_DIR/llamacpp-vulkan-${isa}.nix"
  cat > "$file" << EOF
# llama.cpp with Vulkan GPU acceleration — ${ISA_DISPLAY[$isa]} (aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "${isa}"; }
EOF
  count=$((count + 1))
done

echo "Generated $count variant files"
