{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  cmake,
  copyDesktopItems,
  curl,
  libX11,
  makeDesktopItem,
  nix-update-script,
  python3,
  versionCheckHook,
}:

let
  imgui-src = fetchFromGitHub {
    hash = "sha256-+BuSAXvLvOYOmENzxd1pGDE6llWhTGVu7C3RnoVLVzg=";
    owner = "ocornut";
    repo = "imgui";
    tag = "v1.91.8";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "crusader-no-remorse-decomp";
  version = "1.113.2";

  src = fetchFromGitHub {
    owner = "sebsebseb1982";
    repo = "crusader-no-remorse-decomp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pGRPKokUqNeugLy516CilT+gCk7X9x6ngPrIQ2qle/A=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  postPatch = ''
    substituteInPlace src/platform/http_get.cpp \
      --replace-fail '"libcurl.so.4"' '"${lib.getLib curl}/lib/libcurl.so.4"'
    substituteInPlace tests/core_tests.cpp \
      --replace-fail 'C:\Games\No Regret' 'C:\\Games\\No Regret'
  '';

  nativeBuildInputs = [
    cmake
    copyDesktopItems
  ];

  buildInputs = [
    SDL2
    libX11
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CRUSADER_VERSION" finalAttrs.version)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_IMGUI" "${imgui-src}")
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
  ];

  doCheck = true;
  nativeCheckInputs = [ python3 ];

  installPhase = ''
    runHook preInstall

    install -Dm755 crusader-no-remorse crusader-no-remorse-editor -t $out/share/crusader-no-remorse
    cp -r languages ceiling_lights $out/share/crusader-no-remorse
    mkdir -p $out/bin
    ln -s $out/share/crusader-no-remorse/crusader-no-remorse{,-editor} $out/bin
    install -Dm444 $src/icon.png $out/share/pixmaps/crusader-no-remorse.png

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  desktopItems = [
    (makeDesktopItem {
      name = "crusader-no-remorse";

      categories = [
        "Game"
        "ActionGame"
      ];

      comment = finalAttrs.meta.description;
      desktopName = "Crusader: No Remorse";
      exec = "crusader-no-remorse";
      icon = "crusader-no-remorse";
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Reimplementation of the Crusader: No Remorse engine";
    homepage = "https://github.com/sebsebseb1982/crusader-no-remorse-decomp";
    changelog = "https://github.com/sebsebseb1982/crusader-no-remorse-decomp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux;
    mainProgram = "crusader-no-remorse";
  };
})
