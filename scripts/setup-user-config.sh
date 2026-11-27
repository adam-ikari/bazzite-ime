#!/usr/bin/env bash
# 恢复用户层配置：fcitx5 配置、主题、环境变量、ibus 自启禁用、KDE Wayland 输入法。
# 不需要 sudo，建议在系统分层安装并重启之后执行。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p \
  "$HOME/.config/environment.d" \
  "$HOME/.config/plasma-workspace/env" \
  "$HOME/.config/autostart" \
  "$HOME/.config/fcitx5/conf" \
  "$HOME/.config/fontconfig" \
  "$HOME/.local/share/fcitx5/themes"

echo "==> 复制 fcitx5 配置与主题"
cp -a "$REPO_DIR/config/environment.d/." "$HOME/.config/environment.d/"
cp -a "$REPO_DIR/config/plasma-workspace/env/." "$HOME/.config/plasma-workspace/env/"
cp -f "$REPO_DIR/config/autostart/ibus.desktop" "$HOME/.config/autostart/ibus.desktop"
cp -f "$REPO_DIR/config/fcitx5/profile" "$HOME/.config/fcitx5/profile"
cp -f "$REPO_DIR/config/fcitx5/conf/classicui.conf" "$HOME/.config/fcitx5/conf/classicui.conf"
cp -f "$REPO_DIR/config/fontconfig/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"
cp -a "$REPO_DIR/themes/." "$HOME/.local/share/fcitx5/themes/"

echo "==> 设置 KDE Wayland 输入法为 fcitx5"
python3 - <<'PY'
from pathlib import Path

desired = "/usr/share/applications/org.fcitx.Fcitx5.desktop"
p = Path.home() / ".config" / "kwinrc"
text = p.read_text() if p.exists() else ""
lines = text.splitlines()
out = []
in_wayland = False
replaced = False
insert_at = None

for line in lines:
    if line.startswith("["):
        in_wayland = line.strip() == "[Wayland]"
        if in_wayland and insert_at is None:
            insert_at = len(out)
    if in_wayland and line.startswith("InputMethod["):
        out.append(f"InputMethod[$e]={desired}")
        replaced = True
    else:
        out.append(line)

if not replaced:
    entry = f"InputMethod[$e]={desired}"
    if insert_at is not None:
        out.insert(insert_at + 1, entry)
    else:
        if out and out[-1] != "":
            out.append("")
        out += ["[Wayland]", entry]

p.write_text("\n".join(out).rstrip() + "\n")
print(f"  {p}: InputMethod[$e]={desired}")
PY

echo
echo "==> 检查会话中残留的 IM 环境变量"
for v in GTK_IM_MODULE SDL_IM_MODULE; do
  value="${!v:-}"
  if [ -n "$value" ]; then
    echo "  警告: $v=$value 仍在当前会话中。"
    echo "         若来自 im-config 或 /etc/environment.d，请清除，避免绕过 Wayland 前端。"
  fi
done
case "${QT_IM_MODULES:-}" in
  *wayland*) ;;
  *)
    if [ -n "${QT_IM_MODULE:-}" ]; then
      echo "  警告: QT_IM_MODULE=${QT_IM_MODULE} 且 QT_IM_MODULES 未包含 wayland。"
      echo "         重新登录后由 plasma-workspace/env/90-wayland-im.sh 修正。"
    fi
    ;;
esac

echo
echo "==> 完成。重新登录一次让环境变量与 KDE 设置生效。"
