{
  lib,
  stdenv,
  fetchFromGitea,
  nix-update-script,
  pkg-config,
  lua5_4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fetchit";
  version = "0-unstable-2026-08-12";
  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ lua5_4 ];

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "nzuum";
    repo = "fetchit";
    rev = "da3f5cf58fb2807cf3ae2f2cf4cd65c18e685bd7";
    hash = "sha256-gT+zfJjFxgZcXlCR3crD4QuZlrb5Z9psvdUtAYUTHEo=";
  };

  installPhase = ''
    runHook preInstall
    make install PREFIX=$out
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fastfetch alternative configurable in lua";
    homepage = "https://codeberg.org/nzuum/fetchit";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "fetchit";
    platforms = lib.platforms.all;
  };
})
