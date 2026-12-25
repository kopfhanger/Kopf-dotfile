# nh 包装：每次 `nh os switch/boot/build` 前自动把自定义 AppImage 包更新到最新 release。
#
# Tolaria / Winc 是自定义 AppImage 包装，不是 flake input，所以 `nh -u`
# 不会更新它们。这里在调用真正的 nh 之前运行仓库里的
# nixos/scripts/update-appimages.py，由脚本查询 GitHub release 并改写
# nixos/pkgs/{tolaria,winc}.nix 的 version/tag/hash。
# 脚本失败（例如断网）时只警告并沿用当前固定版本，不会阻塞 nh。
function nh --description 'nh 包装：重建前自动更新 Tolaria/Winc'
    set -l repo (realpath (status dirname)/../..)
    set -l updater "$repo/nixos/scripts/update-appimages.py"

    if test -x "$updater"
        and test (count $argv) -ge 2
        and test "$argv[1]" = os
        and contains -- "$argv[2]" switch boot build test
        "$updater"
    end

    command nh $argv
end
