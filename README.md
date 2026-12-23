# ZWRT F7005MV3 Plus

基于上游 [`fxfall/ZWRT`](https://github.com/fxfall/ZWRT) 的 **ZTE ZXHN F7005MV3** 自动构建仓库，采用「方案 B」：每次构建直接拉上游源码，不维护源码 fork，只注入自己的包选择和 EasyTier 第三方包。上游变化时重新跑 Actions 即可跟上，无需解冲突。

## 包含内容

| 来源 | 包 |
|---|---|
| 上游默认 | ZX279133 NPU 硬件转发、PON/SQM/IPTV 基础套件、LuCI 等 |
| NARIO520 full 的 13 个包 | `luci-app-zte-iptv`（+ `zte-iptv-omcproxy` / `zte-iptv-msd`）、`luci-app-prism`、`luci-app-flowproxy`、`mcfast`、`luci-app-lumen`、`luci-app-zmesh`（+ `zmeshd` / `zmeshd-ir` / `zmesh-ctl`）、`luci-app-zte-audit` + `zte-audit` |
| 额外添加 | `openlist` + `luci-app-openlist`、`luci-app-wol` (+ 中文包)、`easytier` + `luci-app-easytier` |

同时生成 `initramfs.itb`（TTL/TFTP 内存引导救砖）。

## 用法

GitHub Actions → **Build ZWRT F7005MV3 Plus** → Run workflow：
- `upstream_ref`：默认 `next`，跟随上游最新
- `upstream_sha`：可选，锁定某个上游提交
- `easytier_ref`：默认 `main`
- `runner`：默认 `ubuntu-24.04-arm`（GitHub 原生 ARM64 runner，不用 x86 交叉编译；也可填自己的自托管 ARM runner 标签或 `ubuntu-22.04`）

本地构建：
```bash
git clone --depth 1 --branch next https://github.com/fxfall/ZWRT.git ZWRT
git clone --depth 1 https://github.com/EasyTier/luci-app-easytier.git ZWRT/package/easytier-upstream
CONFIG_DIR="$PWD/config" bash scripts/build.sh
```

## 配置说明

- `config/base.config`：机型 + ccache + host LLVM + initramfs
- `config/full-plugins.config`：NARIO520 full 的 13 个包
- `config/extra-packages.config`：OpenList / WOL / EasyTier

要增删插件，改这几个文件即可，不动上游源码。`EasyTier` 默认关闭 WebConsole 省约 8.5 MiB，需要的话在 `config/extra-packages.config` 里打开 `CONFIG_EASYTIER_INCLUDE_WEBCONSOLE=y`。

## 提醒

- 刷机前请阅读上游 [`docs/README.md`](https://github.com/fxfall/ZWRT/blob/next/docs/README.md) 的分区红线，并做好原厂全分区备份。
- 只有 EasyTier 在构建时下载官方预编译 aarch64 二进制（不编译 Rust），其余包都由上游 feeds 现成源码编译；EasyTier 的 musl 兼容性和实机运行未验证。
