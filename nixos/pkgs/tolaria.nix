# Tolaria：Markdown 知识库桌面应用（Tauri 2）。
#
# 官方只发布 AppImage / deb / rpm，没有 Nix 包，nixpkgs 里也没有。
# 这里把官方 AppImage 用 appimageTools 包成一个常规 Nix 包：带 bin/tolaria、
# desktop 文件、hicolor 图标，以及 x-scheme-handler/tolaria 深链注册。
#
# 升级：本仓库 fish 的 nh 包装会在 `nh os switch/boot` 前自动运行
# nixos/scripts/update-appimages.py，查询 GitHub release 并改写下面的
# version / tag / hash。也可以手动运行该脚本，或用 TOLARIA_CHANNEL=alpha
# 跟踪 alpha 预发布；手动改版本时可用
#   nix store prefetch-file --json <新 AppImage URL>
# 取得 hash。
#
# 下载源注意：本机直连 GitHub Releases 只有 ~11 KB/s（94MB 要两小时），
# 所以 urls 第一位放镜像，失败时回退到 GitHub 官方地址（两者内容相同，hash 一致）。
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "tolaria";
  version = "2026.12.4";
  tag = "v2026-12-04";

  src = fetchurl {
    name = "Tolaria_${version}_amd64.AppImage";
    urls = [
      "https://gh.dpik.top/https://github.com/refactoringhq/tolaria/releases/download/${tag}/Tolaria_${version}_amd64.AppImage"
      "https://ghfast.top/https://github.com/refactoringhq/tolaria/releases/download/${tag}/Tolaria_${version}_amd64.AppImage"
      "https://github.com/refactoringhq/tolaria/releases/download/${tag}/Tolaria_${version}_amd64.AppImage"
    ];
    hash = "sha256-/M1i79i/+qf6giPSpPBq89kLcsU91htOdp+Nd2IsYsw=";
  };

  # 单独解包一次，用来取 AppImage 内的 .desktop 与图标。
  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # 从 2026.12.4 起官方 AppImage 不再自带 libepoxy / libnghttp2，需要由
  # appimageTools 的 FHS 环境补齐，否则启动报 libepoxy.so.0: cannot open。
  extraPkgs = pkgs: [
    pkgs.libepoxy
    pkgs.nghttp2
  ];

  extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/Tolaria.desktop $out/share/applications/tolaria.desktop
    cp -r ${appimageContents}/usr/share/icons $out/share
  '';

  meta = {
    description = "Personal knowledge and life management app";
    homepage = "https://tolaria.md";
    license = lib.licenses.agpl3Plus;
    mainProgram = "tolaria";
    platforms = [ "x86_64-linux" ];
  };
}
