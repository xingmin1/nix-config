{
  flake,
  lib,
  pkgs,
  ...
}: let
  packages = flake.inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
in {
  home.packages =
    lib.optional (packages ? genoffice) packages.genoffice
    ++ lib.optional (packages ? officecli) packages.officecli;

}
