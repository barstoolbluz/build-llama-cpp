# CUDA version metadata: version tag → overlay package set name and minimum driver version.
# Used by mkLlamaCpp.nix to select the correct CUDA toolkit overlay.
{
  "12_9" = {
    overlay = "cudaPackages_12_9";
    minDriver = "560";
  };
  "12_8" = {
    overlay = "cudaPackages_12_8";
    minDriver = "550";
  };
  "13_0" = {
    overlay = "cudaPackages_13_0";
    minDriver = "580";
    # Temporary pin for CUDA 13.x until primary nixpkgs is updated
    nixpkgsPin = "https://github.com/NixOS/nixpkgs/archive/50f4bb32ac2918e51a48a50c5d7b143a1518cb7e.tar.gz";
  };
  "13_1" = {
    overlay = "cudaPackages_13_1";
    minDriver = "590";
    nixpkgsPin = "https://github.com/NixOS/nixpkgs/archive/50f4bb32ac2918e51a48a50c5d7b143a1518cb7e.tar.gz";
  };
}
