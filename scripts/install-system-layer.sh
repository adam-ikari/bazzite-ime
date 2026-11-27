#!/usr/bin/env bash
# 安装输入法相关的 rpm-ostree 分层包。
# Bazzite 是不可变系统，输入法必须装在宿主系统层才能注入所有应用。
set -euo pipefail

PKGS=(
  fcitx5
  fcitx5-autostart
  fcitx5-configtool
  fcitx5-gtk
  fcitx5-qt
  fcitx5-rime
  librime-lua
  ibus-rime
)

echo "==> rpm-ostree install: ${PKGS[*]}"
sudo rpm-ostree install -y "${PKGS[@]}"

echo
echo "==> 完成。必须重启才能加载新分层："
echo "    systemctl reboot"
