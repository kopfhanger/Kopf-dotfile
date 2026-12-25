# Kopf-dotfile

个人 dotfiles 配置仓库，**NixOS (笔记本) + CachyOS (台式机)** 双机共享，运行 **Niri + Noctalia v5**。

## 🖥️ 当前环境

| 项目      | 内容                                         |
| --------- | -------------------------------------------- |
| **OS**    | NixOS 27.05 (笔记本) / CachyOS (台式机)       |
| **WM**    | Niri (滚动式平铺合成器)                      |
| **Shell** | Fish                                         |
| **终端**  | Foot (主力) + Rio                            |
| **编辑器**| Zed / Winc / Neovim                          |
| **主题**  | Noctalia v5                                  |
| **字体**  | Maple Mono NF CN (Nerd Font)                 |
| **配色**  | 内置多套配色方案 (via Noctalia)               |

## 📁 配置一览

### 窗口管理器

| 目录         | 说明                                                      |
| ------------ | --------------------------------------------------------- |
| `niri/` | **当前主力** — Niri 统一配置 (NixOS 笔记本 + CachyOS 台式机共享) |
| `misc/hyprland/`  | **储备** — Hyprland 配置 (模块化，含全套动画/装饰/键绑定) |

### 终端

| 目录              | 说明                                              |
| ----------------- | ------------------------------------------------- |
| `foot/`           | **主力终端** — CPU 渲染，轻量快速                 |
| `rio/`            | **备选终端** — GPU 加速，已与 foot 配色/字体对齐  |

### 主题与外观

| 目录          | 说明                                          |
| ------------- | --------------------------------------------- |
| `noctalia/`    | **Noctalia v5** TOML 配置 (独立二进制，非 quickshell) |
| `fastfetch/`  | 系统信息展示 (带自定义 ASCII logo)            |
| `fontconfig/` | 字体渲染配置                                  |
| `misc/hyprland/waybar/` | 状态栏 (Hyprland 用，Niri 下由 Noctalia bar 代替)  |

### Shell

| 目录    | 说明                                                                 |
| ------- | -------------------------------------------------------------------- |
| `fish/` | Fish Shell 配置 (Tide 主题 / FZF / Zoxide / Sponge / Gitnow / fcitx) |

### 编辑器与文件管理

| 目录    | 说明                                |
| ------- | ----------------------------------- |
| `zed/`      | Zed 编辑器配置 + 主题                                |
| `winc/`     | Winc 编辑器配置                                      |
| `yazi/`     | 终端文件管理器 (含插件/主题/快捷键)                  |
| `nautilus/` | Nautilus 右键扩展 (Open in Zed / Winc / VS Code)     |
| `com.tolaria.app/` | Tolaria 笔记设置（仅跟踪 `settings.json`）    |

### 系统工具

| 目录                | 说明                    |
| ------------------- | ----------------------- |
| `btop/`             | 系统资源监控            |
| `fcitx5/`           | Fcitx5 输入法配置       |
| `scripts/link.sh`   | 跨双机幂等软链部署脚本  |

### 其他

| 目录          | 说明                            |
| ------------- | ------------------------------- |
| `nixos/`      | NixOS 26.11pre 配置 (GDM + GNOME/Niri，Home Manager 26.05) |

## 🔧 快速部署

1. **克隆仓库**

    ```bash
    git clone https://github.com/Kopfhanger/Kopf-dotfile ~/workspace/Kopf-dotfile
    ```

2. **运行幂等软链部署脚本（推荐）**

    ```bash
    cd ~/workspace/Kopf-dotfile
    ./scripts/link.sh
    ```

    脚本会根据 `/etc/os-release` 自动区分系统：
    - **CachyOS / NixOS 共享软链**：`noctalia/`、`foot/`、`rio/`、`fish/`、`zed/`、`winc/`、`yazi/`、`btop/`、`fastfetch/`、`fontconfig/`、`fcitx5/`、`com.tolaria.app/settings.json`、`nautilus/extensions/open-in-editors.py`。
    - **NixOS** 自动跳过 `~/.config/niri`（由 `nixos/home.nix` 的 `home.file` 管理）；已有非软链目标会自动带时间戳备份。

3. **或手动创建符号链接**

    > ⚠️ 若目标已存在，先备份原有配置目录，例如：`mv ~/.config/niri ~/.config/niri.bak`

    ```bash
    # 窗口管理器（NixOS 由 Home Manager 管理，可跳过）
    ln -sfn ~/workspace/Kopf-dotfile/niri       ~/.config/niri

    # Noctalia & 外观
    ln -sfn ~/workspace/Kopf-dotfile/noctalia   ~/.config/noctalia
    ln -sfn ~/workspace/Kopf-dotfile/fontconfig ~/.config/fontconfig
    ln -sfn ~/workspace/Kopf-dotfile/fcitx5     ~/.config/fcitx5

    # 终端
    ln -sfn ~/workspace/Kopf-dotfile/foot       ~/.config/foot
    ln -sfn ~/workspace/Kopf-dotfile/rio        ~/.config/rio

    # Shell
    ln -sfn ~/workspace/Kopf-dotfile/fish       ~/.config/fish

    # 编辑器、笔记与文件管理
    ln -sfn ~/workspace/Kopf-dotfile/zed        ~/.config/zed
    ln -sfn ~/workspace/Kopf-dotfile/winc       ~/.config/winc
    ln -sfn ~/workspace/Kopf-dotfile/yazi       ~/.config/yazi
    mkdir -p ~/.config/com.tolaria.app
    ln -sfn ~/workspace/Kopf-dotfile/com.tolaria.app/settings.json \
        ~/.config/com.tolaria.app/settings.json
    mkdir -p ~/.local/share/nautilus-python/extensions
    ln -sfn ~/workspace/Kopf-dotfile/nautilus/extensions/open-in-editors.py \
        ~/.local/share/nautilus-python/extensions/open-in-editors.py

    # 系统工具
    ln -sfn ~/workspace/Kopf-dotfile/btop       ~/.config/btop
    ln -sfn ~/workspace/Kopf-dotfile/fastfetch  ~/.config/fastfetch

    # Hyprland（如果使用）
    ln -sfn ~/workspace/Kopf-dotfile/misc/hyprland   ~/.config/hypr
    ```

4. **安装必要依赖**
    ```bash
    # 终端
    sudo pacman -S foot
    # 其他工具按需安装
    ```

## ⌨️ 快捷键设计原则

由于同时维护了 **Niri** 和 **Hyprland** 两套 WM 配置，终端快捷键在设计时避开了两者共用的 Super 组合键：

- **Super+字母** → 留空给 WM 使用
- **Ctrl+Shift+字母** → 终端内复制/粘贴/全选
- **Alt+数字** → 切换标签页 (不与 WM 的工作区冲突)
- **Super+Alt+字母** → 终端的专属操作 (分屏/跳转等)

详细快捷键见各配置文件内的注释说明。

## 📝 备注

- `niri/` 是当前活跃的 WM 配置（双机共享），`misc/hyprland/` 作为储备保留
- `noctalia/` 是 v5 配置 (TOML 格式)
- 所有配置文件的注释均中文化，方便查阅
