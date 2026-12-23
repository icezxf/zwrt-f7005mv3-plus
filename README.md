# ZWRT F7005MV3 Plus

基于上游 [`fxfall/ZWRT`](https://github.com/fxfall/ZWRT) 的 **ZTE ZXHN F7005MV3** 自动构建仓库。

- `.config`：完整的构建配置（机型 + NARIO520 full 13 包 + OpenList + WOL + EasyTier）
- `packages/`：额外注入的第三方包源码（当前含 EasyTier 官方仓库的 `easytier` / `luci-app-easytier` / `easytier-noweb` 三个 Makefile）；以后要加包，直接把包目录放到 `packages/` 下，并在 `.config` 打开对应 `CONFIG_PACKAGE_*`
- `.github/workflows/build.yml`：每次构建拉最新上游 `fxfall/ZWRT`，注入 `packages/`，用 `.config` 编译，收集全部镜像

## 用法

GitHub Actions → **Build ZWRT F7005MV3 Plus** → Run workflow：
- `upstream_ref`：默认 `next`
- `upstream_sha`：可选，锁定某个上游提交
- `runner`：默认 `ubuntu-24.04-arm`（原生 ARM64 runner，非 x86 交叉编译）

## 产出

- `*squashfs-sysupgrade*.bin`（网页/命令行升级）
- `*initramfs*.itb`（TTL/TFTP 内存引导救砖）
- `*.manifest`、`profiles.json`、`config.full`、`SHA256SUMS.txt`

## 提醒

- 刷机前阅读上游 [`docs/README.md`](https://github.com/fxfall/ZWRT/blob/next/docs/README.md) 的分区红线，并做好原厂全分区备份。
- EasyTier 的 `Makefile` 在构建时下载官方 aarch64 预编译二进制（不编译 Rust），其 musl 兼容性和实机运行未验证。
