#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

OS_ID=""
if [[ -r /etc/os-release ]]; then
    OS_ID="$(awk -F= '/^ID=/{gsub(/"/, "", $2); print $2}' /etc/os-release)"
fi

BACKUP_SUFFIX=".bak.$(date +%Y%m%d-%H%M%S)"

link_item() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" ]]; then
        local current_target
        current_target="$(readlink "$dst")"
        if [[ "$current_target" == "$src" ]]; then
            echo "[ok]   $dst -> $src"
            return 0
        fi
    elif [[ -e "$dst" ]]; then
        mv "$dst" "${dst}${BACKUP_SUFFIX}"
        echo "[bak]  $dst -> ${dst}${BACKUP_SUFFIX}"
    fi

    ln -sfn "$src" "$dst"
    echo "[link] $dst -> $src"
}

echo "Repo: $REPO_DIR (OS: ${OS_ID:-unknown})"

# 双机共享目录（含 rio，确保笔记本同步台式机已与 foot 对齐的 Rio 配置）
for name in noctalia foot rio fish zed winc yazi btop fastfetch fontconfig fcitx5; do
    link_item "$REPO_DIR/$name" "$HOME/.config/$name"
done

# 双机共享单文件
link_item "$REPO_DIR/com.tolaria.app/settings.json" "$HOME/.config/com.tolaria.app/settings.json"
link_item "$REPO_DIR/nautilus/extensions/open-in-editors.py" "$HOME/.local/share/nautilus-python/extensions/open-in-editors.py"

# Niri：NixOS 由 nixos/home.nix 的 home.file 管理，其余发行版直接软链
if [[ "$OS_ID" != "nixos" ]]; then
    link_item "$REPO_DIR/niri" "$HOME/.config/niri"
else
    echo "[skip] $HOME/.config/niri (managed by NixOS Home Manager)"
fi

cat <<'EOF'

完成！建议执行以下命令校验/重载：
  niri validate
  noctalia config validate
  nautilus -q
EOF
