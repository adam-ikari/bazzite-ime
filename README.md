# bazzite-ime

Bazzite（Fedora Kinoite / KDE Plasma 6 / Wayland）上的中文输入法配置记录：

**fcitx5 + fcitx5-rime + 雾凇拼音（rime-ice）**

用来保存和复现「系统分层装了什么」以及「用户层怎么配」。换机或系统重装后按下面顺序执行即可恢复。

## 架构

| 层 | 内容 | 位置 |
| --- | --- | --- |
| 系统分层（rpm-ostree） | 输入法框架、引擎、GTK/Qt 前端 | `layered-packages.txt` |
| 用户层 | fcitx5 配置、主题、环境变量、自启覆盖 | `config/`、`themes/` |
| 下载获得 | 雾凇拼音词库（体积较大，不入库） | `scripts/install-rime-ice.sh` |

## 恢复步骤

```bash
git clone https://github.com/adam-ikari/bazzite-ime.git
cd bazzite-ime

# 1. 装系统分层包（需要 sudo，结束后必须重启）
./scripts/install-system-layer.sh
systemctl reboot

# 2. 恢复用户层配置（重启后再执行）
./scripts/setup-user-config.sh

# 3. 下载部署雾凇拼音词库
./scripts/install-rime-ice.sh
```

最后重新登录一次，让环境变量和 KDE 的 Wayland 输入法设置完全生效。

## 使用

- **Ctrl + Space**：中英文切换
- **F4**：切换输入方案（默认雾凇拼音全拼 `rime_ice`）
- **候选框**：横向排列、鼠标滚轮翻页、深色蓝边主题 `bazzite-blue`（跟随 KDE 强调色）
- 输入 `rq` 能出当前日期，说明 librime-lua 正常加载

## 维护

更新雾凇词库：

```bash
./scripts/install-rime-ice.sh
```

自定义配置请用补丁文件（`~/.local/share/fcitx5/rime/*.custom.yaml`），不要直接改仓库原始 yaml，否则下次更新词库会被覆盖。

查看当前分层：

```bash
rpm-ostree status
rpm-ostree db diff
```

回滚：

```bash
rpm-ostree rollback
systemctl reboot
```

## 说明

- ibus 没有卸载，只是禁用了自启（见 `config/autostart/ibus.desktop`），并保留了 `ibus-rime` 作为备选。
- 字体渲染配置 `config/fontconfig/fonts.conf` 来自 KDE 系统设置 → 字体（hintslight + 全局抗锯齿），不是输入法文件的一部分。
- 主题里 4 个 SVG 来自 fcitx5，见 `NOTICE.md`。
