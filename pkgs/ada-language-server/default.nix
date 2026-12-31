{
  stdenv,
  lib,
  fetchurl,
  autoPatchelfHook,
  gmp,
}:
let
  pname = "ada-language-server";
  version = "2027.0.202610121";

  # AdaCore ships prebuilt ALS binaries (GPL-3.0) for four platforms. The
  # source build needs gprbuild plus submodules; prebuilt is simpler and is
  # what the VS Code extension bundles.
  assets = {
    x86_64-linux = {
      asset = "linux-x64";
      dir = "integration/vscode/ada/x64/linux";
      hash = "sha256-lxXwGbGTnBcYKTWTZzWc0pXwpOlhXW/qCAcFly4iCnA=";
    };
    aarch64-linux = {
      asset = "linux-arm64";
      dir = "integration/vscode/ada/arm64/linux";
      hash = "sha256-APGIK9p7s8Sx1ZRkP1l9UIzXiDN6AxQGXQCgq+Xqy6Y=";
    };
    x86_64-darwin = {
      asset = "darwin-x64";
      dir = "integration/vscode/ada/x64/darwin";
      hash = "sha256-DqziOOn4g1i8wdwhVvu4wzEdwLk3ziCuc9foyTN+YuM=";
    };
    aarch64-darwin = {
      asset = "darwin-arm64";
      dir = "integration/vscode/ada/arm64/darwin";
      hash = "sha256-n0pJRGYT/hlsZhxjwyNduWM7An+XbqrWSJ7wQrMF2uw=";
    };
  };

  asset =
    assets.${stdenv.hostPlatform.system}
    or (throw "ada-language-server: no prebuilt binary for ${stdenv.hostPlatform.system}");
in
  stdenv.mkDerivation {
    inherit pname version;

    src = fetchurl {
      url = "https://github.com/AdaCore/ada_language_server/releases/download/${version}/als-${version}-${asset.asset}.tar.gz";
      inherit (asset) hash;
    };

    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
    buildInputs = lib.optionals stdenv.hostPlatform.isLinux [gmp stdenv.cc.cc.lib];

    installPhase = ''
      runHook preInstall
      install -Dm755 ${asset.dir}/ada_language_server \
        "$out/libexec/ada-language-server/ada_language_server"
      if [ -f ${asset.dir}/libgmp.10.dylib ]; then
        install -Dm644 ${asset.dir}/libgmp.10.dylib \
          "$out/libexec/ada-language-server/libgmp.10.dylib"
      fi
      mkdir -p "$out/bin"
      cat > "$out/bin/ada_language_server" <<EOF
      #!/bin/sh
      exec "$out/libexec/ada-language-server/ada_language_server" "\$@"
      EOF
      chmod +x "$out/bin/ada_language_server"
      runHook postInstall
    '';

    meta = {
      description = "Ada Language Server (ALS) by AdaCore";
      homepage = "https://github.com/AdaCore/ada_language_server";
      license = lib.licenses.gpl3Only;
      platforms = lib.platforms.linux ++ lib.platforms.darwin;
      mainProgram = "ada_language_server";
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    };
  }
