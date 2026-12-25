# 台式机 CachyOS 同步与审查指南

> 本文档面向 **台式机 CachyOS** 上的 Antigravity（或手动执行），用于完成双机 dotfiles 的同步落地，并结合台式机本地实际情况做进一步审查与改进。

## 背景与目标

- 本仓库采用**单分支 `master`** 同时维护两台机器：
  - **笔记本**：NixOS 27.05 + Niri + Noctalia v5
  - **台式机**：CachyOS（Arch 衍生）+ Niri + Noctalia v5（双 4K 显示器）
- 笔记本端已先拉取并合入台式机提交 `0ef5098`、`115dc7d`，完成了一轮重构、跨系统兼容修正与垃圾清理。
- 请台式机端 Antigravity 结合**本文档 + GitHub 最新仓库 + 台式机本地实际配置**：
  1. 安全同步本次改动并完成本地软链/显示器匹配；
  2. 反向审视双机共用配置与台式机本地独有配置，提出或落地进一步改进。

---

## 本次笔记本端改动摘要

### 1. Niri 配置统一（`niri_arch/` + `niri_nix/` → `niri/`）

- 删除了分开的 `niri_arch/` 与 `niri_nix/`，合并为统一的 `niri/` 目录（已通过 `niri validate`）。
- 保留了台式机提交 `115dc7d` 的变更：
  - `niri/outputs.kdl`：台式机副屏已改为 `"DP-3"`；笔记本内屏已改为硬件描述 `"BOE 0x0AC1 Unknown"`（`2560x1600@120.001`）。
  - `niri/binds.kdl`：
    - `Mod+N`：`command -v bennu >/dev/null && exec bennu || exec nautilus`（双机兼容）
    - `Mod+B`：`command -v zen-browser >/dev/null && exec zen-browser || exec zen`（双机兼容）
    - `Mod+T`：保留 `rio`
    - `Mod+D`：因仓库中无主题文件，暂改回默认 `spawn "fuzzel"`
    - `Alt+J`：区域截图自动 `mkdir -p ~/Pictures/Screenshots` 并保存到 `~/Pictures/Screenshots/`
- `niri/config.kdl`：以台式机配置为主（保留 `geometry-corner-radius 15`、`QT_QPA_PLATFORM "wayland;xcb"` 和 `rio` 的 `blur` 窗口规则），并采用 `match namespace="^noctalia-wallpaper"`。

### 2. 新增配置

- **`winc/config.json`**：纳入 Winc 编辑器配置，笔记本 `~/.config/winc` 已软链至仓库 `winc/`。
- **`nautilus/extensions/open-in-editors.py`**：跨发行版 Nautilus 右键扩展，支持在选中文件/目录与目录空白处显示 `Open in Zed` / `Open in Winc`（自动探测 `zeditor`/`zed` 与 `winc`，缺失时自动隐藏菜单项）。

### 3. 跨系统兼容修正

- **`zed/settings.json`**：移除了硬编码的 `"/usr/bin/clangd"`（改走 `PATH` 查找，双机通用）；保留了 `"C++": ["c"]` 与 `"Nix": ["conf"]` 文件类型映射。
- **`yazi/yazi.toml`**：将旧的 `hyprctl`/`nemo`/`kitty`/`codium`/`qimgv`/`krita` opener 统一为双机工具链：`bennu`/`nautilus`、`foot -D`、`nvim`、`zeditor`/`zed`、`winc`、`lazygit`、`loupe`、`gimp`、`satty`、`vlc`/`mpv`、`ouch`、`xdg-open`。
- **完整保留台式机专属/在用配置**：`fontconfig/fonts.conf`（`115dc7d` 最新版）与 `fish/conf.d/cachyos.fish`（`0ef5098`，带 `/etc/os-release` 守卫）均原样保留。

### 4. 清理与权限修正

- 删除了：`misc/ghostty/`（内存泄漏弃用）、`misc/noctalia_v4/`（~30MB 旧版存档）、`reasonix.toml`（不再使用）、`swappy/`（已改用 `satty`）、`nixos/requirements.txt`（未引用），以及 `.gitignore` 中的 `.reasonix`。
- 去掉了 216 个非脚本文件多余的 `+x` 可执行位（`100755 → 100644`），保留 10 个真正带 `#!` 的脚本可执行位（含 `nixos/scripts/update-appimages.py` 与 `misc/hyprland/` 脚本）。
- 更新了 `README.md` 为双机共享说明，补充 `rio/`、`winc/`、`nautilus/`，移除已删目录。

### 5. NixOS 专属改动（CachyOS 可忽略）

- 取消 `nixos-chatgpt` 默认固定 `903`（`nixos/flake.nix`、`nixos/modules/chatgpt.nix`）。
- 新增 `nixos/pkgs/winc.nix`、`nixos/scripts/update-appimages.py`、`fish/functions/nh.fish`，以及 `antigravity-nix` 输入与 `tolaria.nix` 更新。
- `nixos/home.nix` 改指向 `../niri`；`programs.nh.flake` 与 `system.autoUpgrade.flake` 统一改指向 `/home/kopfhanger/workspace/Kopf-dotfile/nixos`。
- 解除 `noctalia` 的 Home Manager 配置生成与手动软链冲突（HM 仅装包，`~/.config/noctalia` 走软链）。
- 去重 `wechat-uos` 与重复 locale；移除未使用的 `programs.thunar.plugins`；补充 `ouch` 与 `brightnessctl`（替换 `alacritty`）；移除与 Fisher 冲突的 `fishPlugins.{tide,fzf-fish,bass,pure}`。
- `nixos/modules/nvidia.nix` 按要求保留（以备日后换用 NVIDIA）。

---

## 台式机 CachyOS 同步落地清单

1. **先检查本地状态再拉取**
   - 在台式机仓库执行 `git status`、`git diff`、`git log -n 5 --oneline`，确认没有未推送改动或冲突后再 `git pull --rebase` / `git pull`，避免覆盖本地内容。
2. **更新 Niri 软链并校验**
   ```bash
   ln -sfn ~/workspace/Kopf-dotfile/niri ~/.config/niri
   niri validate
   ```
3. **把台式机显示器改为硬件描述匹配**
   - 运行 `niri msg outputs`，将 `niri/outputs.kdl` 中的 `"DP-1"` 和 `"DP-3"` 替换为第一行引号内的精确硬件描述（`"厂商 型号 序列号"`），避免以后笔记本外接 DP 显示器撞名。
   - 改完后再次运行 `niri validate`。
4. **纳入 / 软链 `winc/`**
   - 对比台式机本地 `~/.config/winc/config.json`（若存在）与仓库 `winc/config.json`，确认合并后改为软链：
     ```bash
     ln -sfn ~/workspace/Kopf-dotfile/winc ~/.config/winc
     ```
   - 检查 `~/.config/winc/` 下是否有运行时状态或缓存文件需要加入 `.gitignore`。
5. **按需部署 Nautilus 右键扩展**
   - 若台式机使用 Nautilus（确认已安装 `python-nautilus`）：
     ```bash
     mkdir -p ~/.local/share/nautilus-python/extensions
     ln -sfn ~/workspace/Kopf-dotfile/nautilus/extensions/open-in-editors.py \
         ~/.local/share/nautilus-python/extensions/open-in-editors.py
     nautilus -q
     ```
6. **以台式机为准检查并纳入此前暂缓的四项配置**
   - **`noctalia/config.toml`（bar 及组件设置以台式机为准）**：Noctalia 的 bar（`[bar.*]`、`[widget.*]` 等）配置应**以台式机 CachyOS 的实际设置为准**，让仓库和笔记本去贴合台式机（而不是让台式机贴合仓库/笔记本）；对比台式机本地 `~/.config/noctalia/` 后，以台式机版本覆盖更新仓库的 `noctalia/config.toml` 并确保软链指向仓库。
   - **`rio/`**：对比台式机 `~/.config/rio/` 与仓库 `rio/config.toml`，以台式机配置为准更新仓库并确保软链生效。
   - **`fcitx5/`**：检查台式机 `~/.config/fcitx5/`（如 `profile`、`conf/`），只纳入纯配置，忽略缓存/词库/运行时状态。
   - **`com.tolaria.app/settings.json`**：对比台式机本地 Tolaria 设置，仅跟踪 `settings.json`，忽略 `window-state.json` 和与机器路径绑定的 `vaults.json`。

---

## 请台式机 Antigravity 进一步思考与审查的要点

1. **`fuzzel` 主题**：检查台式机是否存在 `~/.config/fuzzel/themes/noctalia` 或自定义 `fuzzel.ini`。若在用，考虑纳入仓库并在 `niri/binds.kdl` 恢复主题参数；否则保持默认 `fuzzel`。
2. **`noctalia/config.toml`（从台式机反向同步到仓库）**：对比台式机本地 `~/.config/noctalia/`（尤其是 bar 与 widget 设置）与仓库 `noctalia/config.toml`，**以台式机设置为主更新仓库**，并留意笔记本专属组件（例如 `battery`，无电池设备会自动隐藏）是否兼容。
3. **跨机命令与桌面配置实测**：
   - 核对 `yazi/yazi.toml` 中各 opener（尤其是 `bennu`、`zed`/`zeditor`、`winc`、`loupe`、`ouch`、`satty`）在台式机上的实际可执行性。
   - 核对 `zed/settings.json`（确认 `clangd`、`clang-format`、`ruff`、`tinymist` 等在台式机正常工作）。
   - 审视 `niri/config.kdl` 中的旧 `Firefox` 窗口规则（主力浏览器已是 Zen）以及 `QT_QPA_PLATFORMTHEME "qt6ct"` 在双机上是否合理。
   - 确认台式机若主力使用 `bennu`（而非 Nautilus），是否需要纳入 `bennu` 自身配置，或为 `bennu` 配置等效的 “Open in Zed / Winc” 右键动作。
4. **`fish/` 检查**：检查 `fish/conf.d/cachyos.fish` 中是否存在过时路径（例如 `/usr/local/lib/python3.14/site-packages`）或不再使用的插件/缩写；检查 `fish_plugins` 与本地已安装插件是否一致。
5. **工程化与进一步清理**：
   - 评估 `misc/` 下剩余归档（`alacritty/`、`cava/`、`hyprland/`、`kitty/`、`mpd/`、`mpv/`、`ncmpcpp/`、`wezterm/`）哪些已彻底弃用可删除，哪些确实要保留。
   - 评估是否增加一个跨双机的幂等软链部署脚本（按 `/etc/os-release` 区分 CachyOS 与 NixOS），减少手动 `ln -sfn`。
6. **跨机兼容约束**：
   - 修改共享目录时，不要破坏 `nixos/` 引用的相对路径（如 `../niri`、`../noctalia`）。
   - 不要在共享配置中硬编码仅 CachyOS/Arch 存在的绝对路径（如 `/usr/bin/...`）；需要区分发行版时，优先使用 `command -v` 回退（如 `bennu || nautilus`、`zeditor || zed`）或系统守卫（如 `fish/conf.d/cachyos.fish`）。
   - 台式机完成同步与审查改进后，可删除本交接文档或将其精简并入 `README.md`。
