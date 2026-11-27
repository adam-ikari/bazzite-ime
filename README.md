# bazzite-ime

Bazzite（Fedora Kinoite / KDE Plasma 6 / Wayland）上的中文输入法配置记录：

**fcitx5 + fcitx5-rime + 雾凇拼音（rime-ice）**

用来保存和复现「系统分层装了什么」以及「用户层怎么配」。换机或系统重装后按下面顺序执行即可恢复。

## 架构

| 层 | 内容 | 位置 |
| --- | --- | --- |
| 系统分层（rpm-ostree） | 输入法框架、引擎、GTK/Qt 前端 | `layered-packages.txt` |
| 用户层 | fcitx5 配置、主题、环境变量、Plasma Wayland 会话环境、自启覆盖 | `config/`、`themes/` |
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

## Wayland 输入法前端与环境变量

`~/.config/environment.d/90-fcitx5.conf` **只**设置 `XMODIFIERS=@im=fcitx`（供 X11 / XWayland
应用走 XIM），刻意不设置 `GTK_IM_MODULE` / `QT_IM_MODULE` / `SDL_IM_MODULE`。

fcitx5 由 KWin 的 Wayland 输入法前端启动（`~/.config/kwinrc` 里的 `[Wayland] InputMethod`，
由 `setup-user-config.sh` 写入）：GTK3/4 走 text-input-v3，Qt5/6 在 KWin 下走 text-input-v2。
这是 [KDE Plasma 的推荐方案](https://fcitx-im.org/wiki/Using_Fcitx_5_on_Wayland#KDE_Plasma)；
如果全局设置了 `GTK_IM_MODULE` / `QT_IM_MODULE`，fcitx5 会提示「推荐使用 Wayland 输入法前端」，
并可能出现候选框闪烁。

Fedora/Bazzite 自带的 `/etc/profile.d/fcitx5.sh` 和 `/etc/X11/xinit/xinputrc` 仍会导出
`GTK_IM_MODULE=fcitx` / `QT_IM_MODULE=fcitx`。仓库里的
`config/plasma-workspace/env/90-wayland-im.sh` 会被安装到
`~/.config/plasma-workspace/env/`，由 startplasma 在启动 KWin 前 source，
在 Wayland 会话中 unset 这些变量，并加上 `QT_IM_MODULES="wayland;fcitx;ibus"`
（Qt 6.7+ 优先 Wayland 前端，XWayland/专有 Qt 应用回退到 im module）。
这样无需 sudo 改动系统包自带的文件。

个别只在 X11/XWayland 下运行的应用若无法输入，再单独给它加变量，例如：

```bash
GTK_IM_MODULE=fcitx <应用命令>
QT_IM_MODULE=fcitx <应用命令>
```

若系统曾用 `im-config` 设过全局 IM，用 `im-config -n none` 清除（或在图形界面选择
“do not set any IM from im-config and use desktop default”）。分层里的 `fcitx5-gtk` /
`fcitx5-qt` 仍然保留，供 XWayland 应用和上述单独设置时使用。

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
- KDE Plasma 下**不要**设置 `GTK_IM_MODULE` / `QT_IM_MODULE` / `SDL_IM_MODULE`：原生 Wayland 应用走 fcitx5 的 Wayland 输入法前端，只有 XWayland 应用需要 `XMODIFIERS=@im=fcitx`。全局设置前三者会导致候选窗口闪烁。详见 [官方说明](https://fcitx-im.org/wiki/Using_Fcitx_5_on_Wayland#KDE_Plasma)。
- 字体渲染配置 `config/fontconfig/fonts.conf` 来自 KDE 系统设置 → 字体（hintslight + 全局抗锯齿），不是输入法文件的一部分。
- 主题里 4 个 SVG 来自 fcitx5，见 `NOTICE.md`。
