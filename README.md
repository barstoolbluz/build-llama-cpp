# llama.cpp Custom Build Environment

This Flox environment builds custom llama.cpp variants with targeted optimizations for specific GPU architectures, CPU instruction sets, and acceleration backends. All 392 variants coexist on a single branch.

## Overview

Pre-built llama.cpp binaries are typically compiled for generic hardware. This project creates **targeted builds** optimized for specific hardware, resulting in:

- **Better performance** - CPU code optimized for specific instruction sets (AVX2, AVX-512, ARMv9)
- **Targeted GPU support** - CUDA builds compiled for your exact SM architecture
- **Multiple backends** - CUDA, Vulkan, and CPU-only (OpenBLAS) variants
- **Pinned and latest** - Stable nixpkgs-pinned builds alongside bleeding-edge git HEAD builds

## Build Matrix

**392 variants** = 196 pinned (nixpkgs) + 196 latest (git HEAD)

| Backend | Pinned | Latest | Description |
|---------|--------|--------|-------------|
| CUDA    | 182    | 182    | SM61-SM120 x ISA x CUDA 12.8/12.9/13.0/13.1 |
| CPU     | 7      | 7      | 5 x86_64 + 2 aarch64, OpenBLAS acceleration |
| Vulkan  | 7      | 7      | 5 x86_64 + 2 aarch64, Vulkan GPU acceleration |

**Pinned variants** build the llama.cpp version from the nixpkgs pin (stable, reproducible).
**Latest variants** build from llama.cpp git HEAD (bleeding-edge, inherently fragile -- nixpkgs patches are skipped).

### Naming Convention

```
llamacpp-{backend}-{isa}                         # CPU/Vulkan pinned
llamacpp-cuda{version}-sm{arch}-{isa}            # CUDA pinned
llamacpp-latest-{backend}-{isa}                  # CPU/Vulkan latest
llamacpp-latest-cuda{version}-sm{arch}-{isa}     # CUDA latest
```

Examples:
- `llamacpp-cpu-avx2` -- CPU-only, AVX2, pinned
- `llamacpp-cuda12_9-sm90-avx512` -- CUDA 12.9, H100, AVX-512, pinned
- `llamacpp-latest-cuda13_1-sm120-avx2` -- CUDA 13.1, R100, AVX2, latest git HEAD
- `llamacpp-vulkan-armv9` -- Vulkan, ARMv9, pinned

### Matrix Constraints

- SM61 (Pascal): restricted to `avx` and `avx2` ISAs only
- SM103 (Blackwell Ultra): CUDA 12.9, 13.0, 13.1 only (no 12.8)
- aarch64 ISAs only available for SM90, SM100, SM103

## Version Matrix

| CUDA Version | Min Driver | Nixpkgs Pin | Notes |
|-------------|------------|-------------|-------|
| 12.8 | 550+ | [`3143103`](https://github.com/NixOS/nixpkgs/tree/3143103d90a4715738aa7974377dce268617574d) | Default pin |
| 12.9 | 560+ | [`3143103`](https://github.com/NixOS/nixpkgs/tree/3143103d90a4715738aa7974377dce268617574d) | Default pin |
| 13.0 | 580+ | [`50f4bb3`](https://github.com/NixOS/nixpkgs/tree/50f4bb32ac2918e51a48a50c5d7b143a1518cb7e) | Separate pin for CUDA 13.x |
| 13.1 | 590+ | [`50f4bb3`](https://github.com/NixOS/nixpkgs/tree/50f4bb32ac2918e51a48a50c5d7b143a1518cb7e) | Separate pin for CUDA 13.x |

CUDA 13.x variants use a second nixpkgs pin because the primary pin does not yet include `cudaPackages_13_x`. This pin will become unnecessary when the primary nixpkgs is updated.

## Complete CUDA Variant Matrix

| GPU Architecture | Capability | GPUs | CUDA Versions | x86_64 ISAs | aarch64 ISAs |
|-----------------|------------|------|---------------|-------------|--------------|
| **SM61** (Pascal) | 6.1 | P40, GTX 1080 Ti | 12.8, 12.9, 13.0, 13.1 | avx, avx2 | -- |
| **SM75** (Turing) | 7.5 | T4, RTX 2080 Ti | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | -- |
| **SM80** (Ampere DC) | 8.0 | A100, A30 | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | -- |
| **SM86** (Ampere) | 8.6 | A40, RTX 3090 | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | -- |
| **SM89** (Ada Lovelace) | 8.9 | L40, RTX 4090 | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | -- |
| **SM90** (Hopper) | 9.0 | H100, H200, L40S | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | armv8_2, armv9 |
| **SM100** (Blackwell) | 10.0 | B200, GB200 | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | armv8_2, armv9 |
| **SM103** (Blackwell Ultra) | 10.3 | B300, GB300 | 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | armv9 |
| **SM120** (Vera Rubin) | 12.0 | R100 | 12.8, 12.9, 13.0, 13.1 | avx, avx2, avx512, avx512bf16, avx512vnni | -- |

### CPU-Only Variants

| Package Name | ISA | Platform |
|-------------|-----|----------|
| `llamacpp-cpu-avx` | AVX | x86_64-linux |
| `llamacpp-cpu-avx2` | AVX2 | x86_64-linux |
| `llamacpp-cpu-avx512` | AVX-512 | x86_64-linux |
| `llamacpp-cpu-avx512bf16` | AVX-512 BF16 | x86_64-linux |
| `llamacpp-cpu-avx512vnni` | AVX-512 VNNI | x86_64-linux |
| `llamacpp-cpu-armv8_2` | ARMv8.2 | aarch64-linux |
| `llamacpp-cpu-armv9` | ARMv9 | aarch64-linux |

CPU variants use OpenBLAS for linear algebra acceleration.

### Vulkan Variants

| Package Name | ISA | Platform |
|-------------|-----|----------|
| `llamacpp-vulkan-avx` | AVX | x86_64-linux |
| `llamacpp-vulkan-avx2` | AVX2 | x86_64-linux |
| `llamacpp-vulkan-avx512` | AVX-512 | x86_64-linux |
| `llamacpp-vulkan-avx512bf16` | AVX-512 BF16 | x86_64-linux |
| `llamacpp-vulkan-avx512vnni` | AVX-512 VNNI | x86_64-linux |
| `llamacpp-vulkan-armv8_2` | ARMv8.2 | aarch64-linux |
| `llamacpp-vulkan-armv9` | ARMv9 | aarch64-linux |

Vulkan variants work with any Vulkan-capable GPU (NVIDIA, AMD, Intel).

## Variant Selection Guide

### Quick Decision Tree

**1. Which GPU backend?**
- NVIDIA GPU with proprietary drivers -> **CUDA** (best performance)
- Any GPU with Vulkan drivers (AMD, Intel, NVIDIA) -> **Vulkan**
- No GPU / CPU-only inference -> **CPU**

**2. Which CUDA version?** (CUDA only)
```bash
# Check driver version
nvidia-smi --query-gpu=driver_version --format=csv,noheader
```

| Driver Version | Supported CUDA |
|---------------|----------------|
| 590+ | 12.8, 12.9, 13.0, **13.1** |
| 580+ | 12.8, 12.9, **13.0** |
| 560+ | 12.8, **12.9** |
| 550+ | **12.8** |

**3. Which GPU architecture?** (CUDA only)
```bash
# Check compute capability
nvidia-smi --query-gpu=compute_cap --format=csv,noheader

# Check GPU model
nvidia-smi --query-gpu=name --format=csv,noheader
```

| Your GPU | Compute Cap | Use Architecture |
|----------|-------------|------------------|
| R100 | 12.0 | **SM120** |
| B300, GB300 | 10.3 | **SM103** |
| B200, GB200 | 10.0 | **SM100** |
| H100, H200, L40S | 9.0 | **SM90** |
| RTX 4090, L4, L40 | 8.9 | **SM89** |
| RTX 3090, A40 | 8.6 | **SM86** |
| A100, A30 | 8.0 | **SM80** |
| T4, RTX 2080 Ti | 7.5 | **SM75** |
| P40, GTX 1080 Ti | 6.1 | **SM61** |

**4. Which CPU ISA?**
```bash
# Check CPU features
lscpu | grep -E 'avx|sve'
```

| If you see... | Platform | Choose |
|--------------|----------|--------|
| `avx512_bf16` | x86-64 | `avx512bf16` |
| `avx512_vnni` | x86-64 | `avx512vnni` |
| `avx512f` | x86-64 | `avx512` |
| `avx2` (no avx512) | x86-64 | `avx2` |
| `avx` (no avx2) | x86-64 | `avx` |
| `sve` and `sve2` | ARM | `armv9` |
| Neither | ARM | `armv8_2` |

**5. Pinned or latest?**
- **Pinned** (`llamacpp-...`): Stable, reproducible builds from the nixpkgs llama.cpp version. Use for production.
- **Latest** (`llamacpp-latest-...`): Builds from git HEAD. Use for testing new features. Inherently fragile.

### Default Recommendations

- **Development/Testing**: `llamacpp-cpu-avx2` (no GPU required, broad compatibility)
- **H100 Datacenter (x86-64)**: `llamacpp-cuda12_9-sm90-avx512`
- **RTX 4090 Workstation**: `llamacpp-cuda12_9-sm89-avx2`
- **RTX 3090 Workstation**: `llamacpp-cuda12_9-sm86-avx2`
- **AWS Graviton3 + H100**: `llamacpp-cuda12_9-sm90-armv9`
- **AMD/Intel GPU (Vulkan)**: `llamacpp-vulkan-avx2`
- **CUDA 13.1 with latest GPU**: `llamacpp-cuda13_1-sm120-avx512`

### Example Use Cases

**Scenario 1: H100 + AMD EPYC (datacenter inference)**
```bash
# Check CPU
lscpu | grep avx512f  # Found AVX-512

# Stable build
flox build llamacpp-cuda12_9-sm90-avx512

# Run inference
./result-llamacpp-cuda12_9-sm90-avx512/bin/llama-cli \
  -m model.gguf -p "Hello" -n 128 -ngl 99
```

**Scenario 2: RTX 4090 + Intel i9 (desktop)**
```bash
flox build llamacpp-cuda12_9-sm89-avx2

./result-llamacpp-cuda12_9-sm89-avx2/bin/llama-server \
  -m model.gguf --host 0.0.0.0 --port 8080 -ngl 99
```

**Scenario 3: CPU-only on an ARM server**
```bash
flox build llamacpp-cpu-armv9

./result-llamacpp-cpu-armv9/bin/llama-cli \
  -m model.gguf -p "Hello" -n 128
```

**Scenario 4: Bleeding-edge build for testing**
```bash
flox build llamacpp-latest-cuda13_1-sm120-avx2

./result-llamacpp-latest-cuda13_1-sm120-avx2/bin/llama-cli --version
```

## Quick Start

```bash
# Build a specific variant
flox build llamacpp-cuda12_9-sm90-avx512

# Test the built executable
./result-llamacpp-cuda12_9-sm90-avx512/bin/llama-cli --version

# Run a model
./result-llamacpp-cuda12_9-sm90-avx512/bin/llama-cli \
  -m /path/to/model.gguf \
  -p "Explain quantum computing in simple terms" \
  -n 256 -ngl 99

# Start the server
./result-llamacpp-cuda12_9-sm90-avx512/bin/llama-server \
  -m /path/to/model.gguf \
  --host 0.0.0.0 --port 8080 -ngl 99

# Build a latest (git HEAD) variant
flox build llamacpp-latest-cpu-avx2
```

## GPU Architecture Reference

**SM120 (Vera Rubin) - Compute Capability 12.0**
- Datacenter: R100
- Driver: NVIDIA 560+
- CUDA: 12.8+

**SM103 (Blackwell Ultra) - Compute Capability 10.3**
- Datacenter: B300, GB300
- Driver: NVIDIA 560+
- CUDA: 12.9+ (nvcc 12.8 does not recognize sm_103)

**SM100 (Blackwell) - Compute Capability 10.0**
- Datacenter: B200, GB200
- Driver: NVIDIA 550+
- Features: FP4 GEMV kernels, blockscaled datatypes

**SM90 (Hopper) - Compute Capability 9.0**
- Datacenter: H100, H200, L40S
- ARM: GH200
- Driver: NVIDIA 525+
- Features: Native FP8, Transformer Engine

**SM89 (Ada Lovelace) - Compute Capability 8.9**
- Consumer: RTX 4090, RTX 4080, RTX 4070 Ti
- Datacenter: L4, L40
- Driver: NVIDIA 520+

**SM86 (Ampere) - Compute Capability 8.6**
- Consumer: RTX 3090, RTX 3090 Ti
- Datacenter: A5000, A40
- Driver: NVIDIA 470+

**SM80 (Ampere Datacenter) - Compute Capability 8.0**
- Datacenter: A100 (40GB/80GB), A30
- Driver: NVIDIA 450+
- Features: Multi-Instance GPU (MIG)

**SM75 (Turing) - Compute Capability 7.5**
- Consumer: RTX 2080 Ti, RTX 2080 Super
- Datacenter: T4, Quadro RTX 8000
- Driver: NVIDIA 418+

**SM61 (Pascal) - Compute Capability 6.1**
- Consumer: GTX 1080, GTX 1080 Ti, P40
- Driver: NVIDIA 390+
- Note: Restricted to AVX and AVX2 ISAs only

### CPU ISA Reference

**AVX (Maximum Compatibility)**
- Hardware: Intel Sandy Bridge+ (2011+), AMD Bulldozer+ (2011+)
- Flags: `-mavx`
- Choose when: Your CPU predates 2013

**AVX2 (Broad Compatibility)**
- Hardware: Intel Haswell+ (2013+), AMD Zen 1+ (2017+)
- Flags: `-mavx2 -mfma -mf16c`
- Choose when: Uncertain about CPU features or need portability

**AVX-512 (General Performance)**
- Hardware: Intel Skylake-X+ (2017+), AMD Zen 4+ (2022+)
- Flags: `-mavx512f -mavx512dq -mavx512vl -mavx512bw -mfma`
- Choose when: You have AVX-512 and need general-purpose performance

**AVX-512 BF16 (BFloat16)**
- Hardware: Intel Cooper Lake+ (2020+), AMD Zen 4+ (2022+)
- Flags: `-mavx512f -mavx512dq -mavx512vl -mavx512bw -mavx512bf16 -mfma`
- Detection: `lscpu | grep bf16`

**AVX-512 VNNI (INT8 Inference)**
- Hardware: Intel Skylake-SP+ (2017+), AMD Zen 4+ (2022+)
- Flags: `-mavx512f -mavx512dq -mavx512vl -mavx512bw -mavx512vnni -mfma`
- Detection: `lscpu | grep vnni`

**ARMv8.2 (ARM Servers - Older)**
- Hardware: ARM Neoverse N1, AWS Graviton2
- Flags: `-march=armv8.2-a+fp16+dotprod`

**ARMv9 (ARM Servers - Modern)**
- Hardware: NVIDIA Grace, AWS Graviton3+, ARM Neoverse V1/V2
- Flags: `-march=armv9-a+sve2+bf16+i8mm`
- Detection: `lscpu | grep sve`

## Architecture

```
build-llamacpp/
├── .flox/
│   ├── env/
│   │   └── manifest.toml                    # Build environment definition
│   └── pkgs/
│       ├── lib/
│       │   ├── mkLlamaCpp.nix               # Single parametric builder function
│       │   ├── cpu-isa.nix                  # 7 ISA definitions (5 x86_64 + 2 aarch64)
│       │   ├── gpu-metadata.nix             # 9 SM architectures with capabilities and GPU names
│       │   └── cuda-metadata.nix            # CUDA version -> overlay name, min driver, optional nixpkgs pin
│       ├── llamacpp-cuda*.nix               # 182 pinned CUDA variant wrappers
│       ├── llamacpp-cpu-*.nix               # 7 pinned CPU variant wrappers
│       ├── llamacpp-vulkan-*.nix            # 7 pinned Vulkan variant wrappers
│       ├── llamacpp-latest-cuda*.nix        # 182 latest CUDA variant wrappers
│       ├── llamacpp-latest-cpu-*.nix        # 7 latest CPU variant wrappers
│       └── llamacpp-latest-vulkan-*.nix     # 7 latest Vulkan variant wrappers
├── scripts/
│   └── generate-variants.sh                 # Regenerates all 392 variant wrapper files
├── CLAUDE.md                                # Claude Code development guidance
└── README.md                                # This file
```

### Parametric Builder Pattern

All build logic lives in a single file: `.flox/pkgs/lib/mkLlamaCpp.nix`. Each of the 392 variant files is a 3-line thin wrapper that calls the builder with specific parameters:

```nix
# Pinned variant example:
# llama.cpp for NVIDIA H100/H200/L40S (SM90) -- AVX2 -- CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx2"; cudaVersion = "12_9"; }

# Latest variant example:
# llama.cpp (git HEAD) for NVIDIA H100/H200/L40S (SM90) -- AVX2 -- CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx2"; cudaVersion = "12_9"; useLatestSource = true; }
```

The builder uses three lookup tables:
- **`cpu-isa.nix`** -- Maps ISA keys to compiler flags and target platform
- **`gpu-metadata.nix`** -- Maps SM architectures to capabilities, GPU names, and ISA/CUDA constraints
- **`cuda-metadata.nix`** -- Maps CUDA version tags to overlay names, minimum driver versions, and optional nixpkgs pins

### How It Works

1. **Base package**: Starts with `llama-cpp` from nixpkgs
2. **CUDA overlay**: For CUDA variants, overlays the correct `cudaPackages_XX_X` and sets `cudaCapabilities`
3. **Override**: Uses `.override { cudaSupport = true; }` and `.overrideAttrs` to customize the build
4. **CPU flags**: Injects ISA-specific flags via `CXXFLAGS`/`CFLAGS` in `preConfigure`
5. **Latest source**: When `useLatestSource = true`, replaces `src` with `builtins.fetchGit` from llama.cpp master, clears nixpkgs patches, and fixes build metadata
6. **Per-CUDA nixpkgs pin**: `cuda-metadata.nix` can specify a `nixpkgsPin` URL per CUDA version. When present, the builder uses that pin instead of the default, allowing newer CUDA versions without changing existing builds

## Publishing to Flox Catalog

```bash
# Publish to your Flox organization
flox publish -o <your-org> llamacpp-cuda12_9-sm90-avx512
flox publish -o <your-org> llamacpp-cpu-avx2

# Users install with:
flox install <your-org>/llamacpp-cuda12_9-sm90-avx512
```

## Extending the Matrix

### Adding a New CUDA Version

1. Add entry to `.flox/pkgs/lib/cuda-metadata.nix` (overlay name, min driver, optional `nixpkgsPin`)
2. Add CUDA version to `cudaVersions` lists in `.flox/pkgs/lib/gpu-metadata.nix`
3. Update `scripts/generate-variants.sh` CUDA arrays
4. Run `bash scripts/generate-variants.sh`

### Adding a New SM Architecture

1. Add entry to `.flox/pkgs/lib/gpu-metadata.nix`
2. Update `scripts/generate-variants.sh` arrays (`ALL_SMS`, etc.)
3. Run `bash scripts/generate-variants.sh`

### Adding a New ISA

1. Add entry to `.flox/pkgs/lib/cpu-isa.nix`
2. Update `scripts/generate-variants.sh` ISA arrays
3. Run `bash scripts/generate-variants.sh`

### Modifying Build Logic

Edit `.flox/pkgs/lib/mkLlamaCpp.nix` -- changes apply to all 392 variants automatically.

## Build Requirements

- **CUDA builds**: Set `requiredSystemFeatures = [ "big-parallel" ]`; need a Nix builder with that feature. No GPU required at build time.
- **CPU/Vulkan builds**: Standard Nix builder.
- **Disk**: ~2-5 GB per variant (llama.cpp is much smaller than PyTorch).
- **Evaluation without building**: `nix eval --raw .#llamacpp-cuda12_9-sm90-avx2.name` to verify the derivation is well-formed.

## Troubleshooting

### Build fails with CUDA not found

Ensure the CUDA overlay is resolving correctly. Check that the CUDA version in your variant exists in the nixpkgs pin being used.

### Latest variant fails to build

Latest variants build from git HEAD with nixpkgs patches removed. If upstream llama.cpp makes breaking changes, latest builds may fail. Use pinned variants for stability.

### Wrong CPU instruction set

If `llama-cli` crashes with "illegal instruction", you chose an ISA your CPU doesn't support. Use `lscpu | grep -E 'avx|sve'` to check and pick a compatible variant.

### CUDA driver version mismatch

Check your installed driver version with `nvidia-smi` and ensure it meets the minimum for your chosen CUDA version (see Version Matrix above).

## Related Documentation

- [llama.cpp GitHub](https://github.com/ggml-org/llama.cpp)
- [NVIDIA CUDA Compute Capabilities](https://developer.nvidia.com/cuda-gpus)
- [Flox Build Documentation](https://flox.dev/docs/reference/command-reference/flox-build/)

## License

This build environment configuration is MIT licensed. llama.cpp itself is MIT licensed.
