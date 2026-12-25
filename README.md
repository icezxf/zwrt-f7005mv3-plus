# ZWRT F7005MV3 Plus

按 [fxfall/ZWRT#269](https://github.com/fxfall/ZWRT/issues/269) 的标准轻量构建仓库，专用于 **ZTE ZXHN F7005MV3**（`zte_f7005mv3`）。

```text
├── configs/my.config                  # 机型与插件配置
└── .github/workflows/build-zwrt.yml   # GitHub Actions 自动编译 + ccache/dl 缓存 + Release 发布
```

## 使用

Actions → **Build ZWRT Firmware** → Run workflow：
- `config_file`：默认 `configs/my.config`
- `enable_ccache`：默认开启 `ccache + dl` 缓存（首次建缓存，后续 15–25 分钟）
- `all_kmods`：可选，同时打包全部 kmod 模块用于自建软件源

## 包含插件

full 13 包 + ZTE SQM + fwupdate + OpenList + WOL + EasyTier（EasyTier 由工作流的 `Add custom feeds / plugins` 步骤克隆 `EasyTier/luci-app-easytier` 到 `package/custom/`）。

## 在线升级

配置中已启用 `luci-app-fwupdate`，将升级插件的目标仓库改为 `icezxf/zwrt-f7005mv3-plus` 即可在 LuCI 中检测并升级本仓库 Release。
