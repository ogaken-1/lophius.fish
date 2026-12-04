{
  pkgs ? import <nixpkgs> { },
}:
let
  fishWithPlugins = pkgs.wrapFish {
    pluginPkgs = [
      pkgs.fishPlugins.fishtape_3
    ];
  };
in
pkgs.mkShellNoCC {
  buildInputs = [
    fishWithPlugins
    pkgs.fzf
    pkgs.tree
    pkgs.fd
    pkgs.just
  ];
}
