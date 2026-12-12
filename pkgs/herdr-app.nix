{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  libGL,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  herdr-core,
}:
let
  # Update version and both hashes together from https://releases.herdr.dev/app/latest.json
  # (check its core_min against herdr-core.nix).
  version = "0.1.21";
  releases = {
    aarch64-linux = {
      target = "linux-aarch64";
      hash = "sha256-z19gdynL0qZxQs7q37CAbO8HxzZ+TofcOADlPvuLv6I=";
    };
    x86_64-linux = {
      target = "linux-x86_64";
      hash = "sha256-vNUFWyMJJozdnn+ktt36Pjq8XG/7Ez3L5hzqRKSlHTU=";
    };
  };
  release = releases.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "herdr-app";
  inherit version;

  src = fetchurl {
    url = "https://releases.herdr.dev/app/${version}/herdr-app-${release.target}.tar.gz";
    inherit (release) hash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];
  buildInputs = [
    stdenv.cc.cc
    libxcb
    libxkbcommon
  ];
  # dlopen'd by the GPUI window layer at runtime.
  runtimeDependencies = [
    libGL
    vulkan-loader
    wayland
    libxkbcommon
  ];

  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "herdr-app";
      desktopName = "Herdr";
      comment = "Terminals and coding agents that keep running";
      exec = "herdr-app";
      icon = "herdr-app";
      categories = [ "Development" ];
      startupWMClass = "herdr-app";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-app "$out/libexec/herdr-app/herdr-app"
    install -Dm444 herdr-app.svg "$out/share/icons/hicolor/scalable/apps/herdr-app.svg"
    install -Dm444 LICENSE "$out/share/licenses/herdr-app/LICENSE"
    runHook postInstall
  '';

  # Nix owns updates; the packaged core is found on PATH ahead of ~/.local/bin.
  postFixup = ''
    makeWrapper "$out/libexec/herdr-app/herdr-app" "$out/bin/herdr-app" \
      --set HERDR_APP_NO_UPDATE 1 \
      --prefix PATH : ${lib.makeBinPath [ herdr-core ]}
  '';

  meta = {
    description = "Herdr desktop: spaces of terminals and coding agents, kept running by herdr-core";
    homepage = "https://herdr.dev";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames releases;
    mainProgram = "herdr-app";
  };
}
