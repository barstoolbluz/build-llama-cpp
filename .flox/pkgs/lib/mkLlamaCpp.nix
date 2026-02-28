# Parametric llama.cpp builder
# Creates optimized llama.cpp variants for CUDA, CPU-only (OpenBLAS), and Vulkan backends.
#
# Arguments:
#   backend:     "cuda" | "cpu" | "vulkan"
#   sm:          SM architecture number (e.g., "90") — required for CUDA
#   isa:         CPU ISA key from cpu-isa.nix (e.g., "avx2", "armv9")
#   cudaVersion: "12_9" | "12_8" — required for CUDA
{ backend, sm ? null, isa, cudaVersion ? null }:

let
  # ── Lookup tables ─────────────────────────────────────────────────────
  cpuISAs  = import ./cpu-isa.nix;
  gpuMeta  = import ./gpu-metadata.nix;
  cudaMeta = import ./cuda-metadata.nix;

  # ── ISA configuration ────────────────────────────────────────────────
  isaConfig = cpuISAs.${isa};
  platform  = isaConfig.platform;

  # ── Backend flags ────────────────────────────────────────────────────
  isCuda   = backend == "cuda";
  isVulkan = backend == "vulkan";

  # ── CUDA-specific lookups ────────────────────────────────────────────
  smMeta   = if isCuda then gpuMeta.${sm}    else null;
  cudaInfo = if isCuda then cudaMeta.${cudaVersion} else null;

  # ── Variant naming ───────────────────────────────────────────────────
  variantName =
    if isCuda   then "llamacpp-cuda${cudaVersion}-sm${sm}-${isa}"
    else if isVulkan then "llamacpp-vulkan-${isa}"
    else "llamacpp-cpu-${isa}";

  # ── Description ──────────────────────────────────────────────────────
  gpuDisplayName =
    if isCuda then
      (if platform == "aarch64-linux" then smMeta.aarch64GpuNames else smMeta.gpuNames)
    else null;

  cudaDisplayVersion = builtins.replaceStrings [ "_" ] [ "." ] cudaVersion;

  description =
    if isCuda then
      "llama.cpp for NVIDIA ${gpuDisplayName} (SM${sm}) — ${isaConfig.name} — CUDA ${cudaDisplayVersion} (driver ${cudaInfo.minDriver}+)"
    else if isVulkan then
      "llama.cpp with Vulkan GPU acceleration — ${isaConfig.name}"
    else
      "llama.cpp CPU-only with OpenBLAS — ${isaConfig.name}";

  # ── Pinned nixpkgs ──────────────────────────────────────────────────
  nixpkgs_pinned = import (builtins.fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/0182a361324364ae3f436a63005877674cf45efb.tar.gz";
  }) ({
    config = {
      allowUnfree = true;
    } // (if isCuda then {
      cudaSupport = true;
      cudaCapabilities = [ smMeta.capability ];
    } else {});
  } // (if isCuda then {
    overlays = [ (final: prev: { cudaPackages = final.${cudaInfo.overlay}; }) ];
  } else {}));

  inherit (nixpkgs_pinned) lib;

in
  (nixpkgs_pinned.llama-cpp.override ({
    cudaSupport   = isCuda;
    vulkanSupport = isVulkan;
  })).overrideAttrs (oldAttrs: {
    pname = variantName;

    preConfigure = (oldAttrs.preConfigure or "") + ''
      export CXXFLAGS="${lib.concatStringsSep " " isaConfig.flags} $CXXFLAGS"
      export CFLAGS="${lib.concatStringsSep " " isaConfig.flags} $CFLAGS"
    '';

    meta = oldAttrs.meta // {
      inherit description;
      platforms = [ platform ];
    };
  } // (if isCuda then {
    requiredSystemFeatures = [ "big-parallel" ];
    NIX_BUILD_CORES = 16;
  } else {}))
