#!/usr/bin/env bash
# 下载并部署雾凇拼音（rime-ice）到 fcitx5 的 rime 用户目录。
# 词库体积较大，不入库，每次运行都从镜像/官方源拉取最新版。
set -euo pipefail

RIME_DIR="$HOME/.local/share/fcitx5/rime"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

URLS=(
  "https://mirror.nju.edu.cn/github-release/iDvel/rime-ice/LatestRelease/full.zip"
  "https://github.com/iDvel/rime-ice/releases/latest/download/full.zip"
)

echo "==> 下载雾凇拼音 full.zip"
ok=0
for url in "${URLS[@]}"; do
  echo "  尝试: $url"
  if curl -fL --retry 2 --connect-timeout 15 --max-time 180 -o "$TMP/full.zip" "$url"; then
    ok=1
    break
  fi
done
if [ "$ok" -ne 1 ] || [ ! -s "$TMP/full.zip" ]; then
  echo "下载失败，请检查网络" >&2
  exit 1
fi

echo "==> 部署到 $RIME_DIR"
OLD=""
if [ -d "$RIME_DIR" ] && [ "$(ls -A "$RIME_DIR" | wc -l)" -gt 0 ]; then
  OLD="${RIME_DIR}.bak.$(date +%s)"
  mv "$RIME_DIR" "$OLD"
  echo "  旧配置已备份到: $OLD"
fi
mkdir -p "$RIME_DIR"
unzip -q -o "$TMP/full.zip" -d "$RIME_DIR"

# 保留已经学过的用户词库
if [ -n "$OLD" ]; then
  for db in "$OLD"/*.userdb; do
    [ -d "$db" ] && cp -a "$db" "$RIME_DIR/"
  done
  [ -f "$OLD/user.yaml" ] && cp -f "$OLD/user.yaml" "$RIME_DIR/"
fi

echo
echo "==> 完成，共 $(find "$RIME_DIR" -type f | wc -l) 个文件。"
echo "    重启 fcitx5 或重新登录以重新部署词库："
echo "    fcitx5 -r    # 或 pkill fcitx5 && fcitx5 &"
