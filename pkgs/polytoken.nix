{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
}:
let
  releases = {
    aarch64-linux = {
      platform = "linux-arm64";
      hash = "sha256-GDGtsdEeC5JFZfsMbaOQH6OyK6m9OqHlAxIIrOkGBZw=";
    };

    # TODO: FIX THIS I HAVE NOT UPDATED THESE HASHES
    x86_64-linux = {
      platform = "linux-amd64";
      hash = "sha256-yECoopmobcNos78rjpKcLfwI+RCH0ORLcCOJno4h1f0=";
    };
    aarch64-darwin = {
      platform = "macos-arm64";
      hash = "sha256-UQ+W1sYkcuaWfyVk/dGd7/FkTLFve95G1chTAM6CEYY=";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "polytoken";
  version = "0.9.11";

  # Official stable-channel binaries; hashes from SHA256SUMS.linux/macos.
  src = fetchurl {
    url = "https://dl.polytoken.dev/${finalAttrs.version}/${release.platform}/polytoken";
    inherit (release) hash;
  };

  dontUnpack = true;
  dontStrip = true;
  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/polytoken"
    runHook postInstall
  '';

  meta = {
    description = "Terminal-based AI coding agent";
    homepage = "https://polytoken.dev";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.unfree;
    mainProgram = "polytoken";
    platforms = builtins.attrNames releases;
  };
})
