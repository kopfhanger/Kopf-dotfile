# CachyOS-specific user settings. NixOS manages its own Fish configuration.
if not string match --quiet --regex '^ID="?cachyos"?$' < /etc/os-release
    return
end

abbr -a b --function projectdo_build
abbr -a r --function projectdo_run
abbr -a t --function projectdo_test
abbr -a p --function projectdo_tool

set -gx GTK_IM_MODULE fcitx
set -gx QT_IM_MODULE fcitx
set -gx XMODIFIERS @im=fcitx
set -gx SDL_IM_MODULE fcitx
set -gx GLFW_IM_MODULE ibus  # 某些游戏可能需要这个

set -gx BROWSER zen-browser

# fish_add_path 会去重，使用 $HOME 便于复用。
fish_add_path --append --move "$HOME/.local/bin"
