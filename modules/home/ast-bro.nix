{
  config,
  flake,
  lib,
  pkgs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
  astBroPackage = flake.inputs.ast-bro.packages.${system}.default;
  astBroBinary = "${astBroPackage}/bin/ast-bro";
  installForAgent = target: ''
    ${astBroBinary} install --target ${target} --global --force
  '';
in {
  # ast-bro 与 sb 由 resource-control 模块提供受 cgroup 隔离的入口。
  # 激活阶段只安装 prompt、hook 和 subagent 配置，不触碰 Magpie 管理的 skill 目录。
  home.activation.astBroAgentSetup = lib.hm.dag.entryAfter ["writeBoundary"] ''
    export HOME=${lib.escapeShellArg config.home.homeDirectory}

    ${installForAgent "codex"}
    ${installForAgent "claude-code"}
  '';
}
