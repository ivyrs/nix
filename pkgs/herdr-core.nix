{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  # Update version and both hashes together from https://releases.herdr.dev/core/latest.json
  # (hashes there are hex sha256; convert with `nix hash convert --to sri --hash-algo sha256`).
  version = "0.1.23";
  releases = {
    aarch64-linux = {
      target = "linux-aarch64";
      hash = "sha256-fqLUo+0dW4uTMx9yZmqr9uIZ3HPBeRqEq0/0pu+TSD0=";
    };
    x86_64-linux = {
      target = "linux-x86_64";
      hash = "sha256-wneaGD2NrlGD4Io0krf8sk6V1domOGQoNlqISpwCBm0=";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "herdr-core";
  inherit version;

  src = fetchurl {
    url = "https://releases.herdr.dev/core/${version}/herdr-core-${release.target}.tar.gz";
    inherit (release) hash;
  };
  sourceRoot = ".";

  # Upstream ships a static binary.
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-core "$out/bin/herdr-core"
    ln -s herdr-core "$out/bin/hc"
    install -Dm444 LICENSE "$out/share/licenses/herdr-core/LICENSE"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/herdr-core" --version | grep -q "^hc ${version}"
  '';

  meta = {
    description = "Herdr's terminal server (hc): keeps terminals and agents running when the app closes";
    homepage = "https://github.com/herdrdev/herdr-core";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames releases;
    mainProgram = "hc";
  };
}
