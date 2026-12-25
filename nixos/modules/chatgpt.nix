# ChatGPT 桌面版（直接跟随上游 csoftware-arigpt/nixos-chatgpt）。
# 26.1218 起新增 native/remote-control-device-key.node，依赖 tpm2-tss
# （libtss2-esys / libtss2-mu / libtss2-tcti-device）；上游打包若尚未补齐，
# 这里通过 overrideAttrs 补进 buildInputs 以通过 auto-patchelf。
{ pkgs, inputs, ... }:

let
  upstream = inputs.nixos-chatgpt.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt;
  chatgpt = upstream.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.tpm2-tss ];
  });
in
{
  environment.systemPackages = [ chatgpt ];
}
