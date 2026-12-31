{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
  # Where the game is kept, e.g. "$HOME/Games/SecurityBreachFurysRage".
  # null: ~/.local/share/security-breach-furys-rage
, gameFolder ? null
}:

let
  # Only its d3d9.dll, for 32-bit programs
  dxvk = fetchurl {
    url = "https://github.com/doitsujin/dxvk/releases/download/v2.7.1/dxvk-2.7.1.tar.gz";
    hash = "sha256-2Fznx59X7NdlqqG55wB8uHXm/en20zHfeZvOc9UTzoc=";
  };

  wrapperArgs = [
    "--set" "SECURITYBREACHFURYSRAGE_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export SECURITYBREACHFURYSRAGE_DIR="''${SECURITYBREACHFURYSRAGE_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "security-breach-furys-rage";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./security-breach-furys-rage ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "security-breach-furys-rage";
      desktopName = "Security Breach: Fury's Rage";
      comment = "Freddy and his friends fight their way through";
      exec = "security-breach-furys-rage";
      icon = "security-breach-furys-rage";
      categories = [ "Game" ];
      startupWMClass = "security breach fury's rage.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 security-breach-furys-rage $out/bin/security-breach-furys-rage
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/security-breach-furys-rage.png
    mkdir -p $out/share/security-breach-furys-rage
    tar -xzf ${dxvk} -C $out/share/security-breach-furys-rage --strip-components=2 dxvk-2.7.1/x32/d3d9.dll
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/security-breach-furys-rage ${lib.escapeShellArgs wrapperArgs} --set SECURITYBREACHFURYSRAGE_DXVK $out/share/security-breach-furys-rage/d3d9.dll
  '';

  meta = {
    description = "Setup and launcher for Security Breach: Fury's Rage (2021) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/security-breach-furys-rage";
    license = lib.licenses.mit;
    mainProgram = "security-breach-furys-rage";
    platforms = [ "x86_64-linux" ];
  };
}
