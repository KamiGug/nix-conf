{inputs, ...}: final: prev: let
  inherit (prev) lib;
  fs = import ../lib/fs.nix {inherit lib;};
  overlayPaths =
    builtins.filter (p: builtins.baseNameOf p != "default.nix")
    (fs.readModules {
      dir = ./.;
      mode = "array";
      stopOnDefault = false;
    });
  overlays = map (p: (import p) inputs) overlayPaths;
in
  lib.composeManyExtensions overlays final prev
