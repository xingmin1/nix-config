{...}: {
  perSystem = {pkgs, ...}: {
    packages.billion-context = pkgs.buildNpmPackage {
      pname = "billion-context";
      version = "0.1.217";
      src = pkgs.fetchurl {
        url = "https://registry.npmjs.org/billion-context/-/billion-context-0.1.217.tgz";
        hash = "sha256-PeG+dMIb2WwyEvObcVOgmPmPytdnXI45iuZbLvh/aq8=";
      };

      npmDepsHash = "sha256-plzKzdcQSwpRNXn8+7s6zJ3v6z9RUu+y34Q3xAOMAsc=";
      npmDepsFetcherVersion = 2;
      npmFlags = ["--legacy-peer-deps" "--omit=dev"];
      postPatch = ''
        cp ${../data/billion-context-package-lock.json} package-lock.json
        ${pkgs.jq}/bin/jq 'del(.scripts, .devDependencies)' package.json > package.json.tmp
        mv package.json.tmp package.json
      '';
      dontNpmBuild = true;
      nativeBuildInputs = [pkgs.makeWrapper];

      installPhase = ''
        runHook preInstall
        install -d "$out/lib/node_modules/billion-context" "$out/bin"
        cp -R dist docs website hermes-plugin dsh.bundle.patch.yml LICENSE package.json \
          "$out/lib/node_modules/billion-context/"
        cp -R node_modules "$out/lib/node_modules/billion-context/"
        makeWrapper ${pkgs.nodejs}/bin/node "$out/bin/bili" \
          --add-flags "$out/lib/node_modules/billion-context/dist/index.js"
        ln -s bili "$out/bin/bili-proxy"
        runHook postInstall
      '';

      meta = {
        description = "Context-compression proxy for AI coding agents";
        homepage = "https://github.com/ranxianglei/billion-context";
        license = pkgs.lib.licenses.mit;
        mainProgram = "bili";
      };
    };
  };
}
