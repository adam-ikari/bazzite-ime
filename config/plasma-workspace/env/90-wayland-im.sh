# KDE Plasma / Wayland：让 fcitx5 走 KWin 的 Wayland 输入法前端。
# 由 startplasma 在启动 KWin 之前 source（见 /usr/libexec/plasma-sourceenv.sh），
# 用来覆盖 Fedora 包 /etc/profile.d/fcitx5.sh 和 /etc/X11/xinit/xinputrc
# 全局设置的 GTK_IM_MODULE / QT_IM_MODULE。
if [ "${XDG_SESSION_TYPE:-}" = "wayland" ]; then
  unset GTK_IM_MODULE QT_IM_MODULE SDL_IM_MODULE INPUT_METHOD
  # XIM 仍然需要，供 X11 / XWayland 应用使用
  export XMODIFIERS=@im=fcitx
  # Qt 6.7+：优先 Wayland 前端，必要时回退到 im module
  export QT_IM_MODULES="wayland;fcitx;ibus"
fi
