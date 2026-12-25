{ config, pkgs, ... }:

{

  # niri设置
  programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
   fuzzel
   brightnessctl
   bibata-cursors
  ];

  environment.variables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";  
  };

  # Niri 会话里 xdg-desktop-portal-gnome 会判定为非兼容显示服务器，只暴露
  # settings，没有 FileChooser 接口；所有程序的“打开文件夹/保存文件”会直接
  # 失败且没有任何反应。文件选择器强制走 gtk 后端（GTK 原生文件对话框）。
  xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = "gtk";
}
