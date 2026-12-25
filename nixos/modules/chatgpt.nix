# ChatGPT 桌面版（直接跟随上游 csoftware-arigpt/nixos-chatgpt）。
{ pkgs, inputs, ... }:

{
  environment.systemPackages = [
    inputs.nixos-chatgpt.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt
  ];
}
