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
}
