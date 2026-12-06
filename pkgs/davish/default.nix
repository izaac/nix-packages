{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  makeDesktopItem,
  copyDesktopItems,
  webkitgtk_4_1,
  gtk3,
  glib,
  gdk-pixbuf,
  libsoup_3,
  glib-networking,
  gsettings-desktop-schemas,
}: let
  version = "1.15.4";
in
  stdenv.mkDerivation {
    pname = "davish";
    inherit version;

    src = fetchurl {
      url = "https://github.com/2hjaito/davish/releases/download/v${version}/Davish-v${version}-linux-amd64.tar.gz";
      hash = "sha256-75wvudIDMMwzyAR0l6a1w3MV9hMhhMLPvg7ve9za4Lg=";
    };

    # Prebuilt Tauri binary; nothing to configure or compile.
    dontConfigure = true;
    dontBuild = true;

    nativeBuildInputs = [
      autoPatchelfHook
      wrapGAppsHook3
      copyDesktopItems
    ];

    buildInputs = [
      webkitgtk_4_1
      gtk3
      glib
      gdk-pixbuf
      libsoup_3
      glib-networking
      gsettings-desktop-schemas
    ];

    # The tarball is flat: Davish (binary), davish.png (icon), and an
    # install-desktop.sh we ignore in favor of our own desktop item.
    unpackPhase = ''
      runHook preUnpack
      tar -xzf $src
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 Davish $out/bin/davish
      install -Dm644 davish.png $out/share/icons/hicolor/256x256/apps/davish.png
      runHook postInstall
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "davish";
        exec = "davish";
        icon = "davish";
        desktopName = "Davish";
        comment = "Manage Linux servers over SSH";
        categories = ["Network" "System"];
        startupWMClass = "Davish";
        terminal = false;
      })
    ];

    meta = {
      description = "A desktop for Linux servers over plain SSH";
      homepage = "https://davish.app";
      changelog = "https://github.com/2hjaito/davish/releases";
      license = lib.licenses.gpl3Only;
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      mainProgram = "davish";
      platforms = ["x86_64-linux"];
    };
  }
