{ stdenvNoCC, fetchurl }:
let
  version = "0.12.0";
  releases = {
    x86_64-linux = {
      platform = "linux-x86_64";
      hash = "sha256-wxfhbPkmuFPFi9Md69q4VKHgnePDMdL7Fljgl9VHDWc=";
    };
    aarch64-linux = {
      platform = "linux-aarch64";
      hash = "sha256-bvOUDlqBYBuv9/f3ajhcslJJAUMRbILNfJkdYSvpHJQ=";
    };
    x86_64-darwin = {
      platform = "macos-x86_64";
      hash = "sha256-rvFlCCa6JYqVUQ+75DhevHht+KXXcrdvIJ0fp+rpGRg=";
    };
    aarch64-darwin = {
      platform = "macos-arm64";
      hash = "sha256-YcjPeP0qkfUPEahO6c4WAQAZB2SFbbAa36XOPZRSTgE=";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "r-rig";
  inherit version;
  src = fetchurl {
    url = "https://github.com/r-lib/rig/releases/download/v${version}/rig-${release.platform}-${version}.tar.gz";
    inherit (release) hash;
  };
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p "$out"
    cp -r bin share "$out/"
  '';
}
