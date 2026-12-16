{
  lib,
  appimageTools,
  fetchurl,
}:
let
  # Upstream publishes x86_64 AppImages only; bump both fields together
  # (.github/workflows/update.yml does this automatically once hosted).
  pname = "learnharness";
  version = "0.9.1";

  src = fetchurl {
    url = "https://github.com/amosblomqvist/learnharness/releases/download/v${version}/LearnHarness-${version}-x86_64.AppImage";
    hash = "sha256-BOceYbozrCeK8Lb2aD3rmwywm57indzG/QZNuE4tHB8=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    # Desktop entry shipped inside the AppImage, repointed at our wrapper.
    # Keeps upstream's flags: --no-sandbox (chrome-sandbox cannot be setuid in the store).
    install -Dm644 ${appimageContents}/${pname}.desktop $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'

    # Upstream ships a single 512x512 icon.
    install -Dm644 \
      ${appimageContents}/usr/share/icons/hicolor/512x512/apps/${pname}.png \
      $out/share/icons/hicolor/512x512/apps/${pname}.png
  '';

  meta = {
    description = "Agent harness for learning difficult things (wrapped upstream AppImage)";
    homepage = "https://github.com/amosblomqvist/learnharness";
    downloadPage = "https://github.com/amosblomqvist/learnharness/releases";
    license = lib.licenses.agpl3Only;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
