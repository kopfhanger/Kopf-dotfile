# Winc：Rust + 自研 CPUI 的桌面文本/代码编辑器。
#
# 官方只发布 AppImage / deb / rpm，nixpkgs 里没有。这里用 appimageTools
# 包成常规 Nix 包（bin/winc、desktop 文件与图标）。
#
# 升级：本仓库 fish 的 nh 包装会在 `nh os switch/boot` 前自动运行
# nixos/scripts/update-appimages.py，查询 GitHub release 并改写下面的
# version / tag / hash。也可以手动运行该脚本；手动改版本时可用
#   nix store prefetch-file --json <新 AppImage URL>
# 取得 hash。
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "winc";
  version = "0.3.1030";
  tag = "v0.3.1030";

  src = fetchurl {
    name = "Winc-${version}-linux-x64.AppImage";
    urls = [
      "https://gh.dpik.top/https://github.com/DEEIX-AI/Winc/releases/download/${tag}/Winc-${version}-linux-x64.AppImage"
      "https://ghfast.top/https://github.com/DEEIX-AI/Winc/releases/download/${tag}/Winc-${version}-linux-x64.AppImage"
      "https://github.com/DEEIX-AI/Winc/releases/download/${tag}/Winc-${version}-linux-x64.AppImage"
    ];
    hash = "sha256-hqpG3vCk7Iw2/009g3PP3SL+phrJ4SU+yG0uxKub1OQ=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/winc.desktop $out/share/applications/winc.desktop
    cp -r ${appimageContents}/usr/share/icons $out/share
  '';

  meta = {
    description = "A lighter, faster desktop code editor";
    homepage = "https://winc.si";
    license = lib.licenses.gpl3Only;
    mainProgram = "winc";
    platforms = [ "x86_64-linux" ];
  };
}
