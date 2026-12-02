{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  wayland,
  libxkbcommon,
  vulkan-loader,
  udev,
  alsa-lib,
  background ? null, # optional: eigenes Hintergrundbild (PNG)
}:

rustPlatform.buildRustPackage {
  pname = "fggreeter";
  version = "0.1.0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "VirgileHenry";
    repo = "fggreeter";
    rev = "f56de2df54e378d129a89f4a2e6887165d90aa60";
    hash = "sha256-EEWRPwvWFkod+GIpJh9+1Ydv1Y2aWtA9+ivleQ2UC08=";
  };

  # Erst falsch lassen -> Build bricht ab und zeigt den richtigen Hash ("got: ...")
  cargoHash = "sha256-5OMh4sfbhBa+1w0/2A7DwgI4Nc0Lc+AVmO9mbeSVJl0=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];
  buildInputs = [
    wayland
    libxkbcommon
    udev
    alsa-lib
  ];

  # Bevy lädt Bilder + 3D-Modell zur Laufzeit aus assets/
  postInstall = ''
    mkdir -p $out/share/fggreeter
    cp -r assets $out/share/fggreeter/
  ''
  + lib.optionalString (background != null) ''
    cp ${background} $out/share/fggreeter/assets/images/background.png
  '';

  # winit/wgpu laden diese Bibliotheken erst zur Laufzeit (dlopen)
  postFixup = ''
    wrapProgram $out/bin/fggreeter \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          wayland
          libxkbcommon
          vulkan-loader
        ]
      } \
      --set BEVY_ASSET_ROOT $out/share/fggreeter
  '';

  meta.description = "Fighting-Game-Greeter für greetd";
}
