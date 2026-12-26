#!/usr/bin/env python3
"""Generate release notes with the actual installed plugin list from the image manifest."""
import argparse
import re

KEY_PACKAGES = [
    # NARIO520 full (13)
    "luci-app-zte-iptv", "zte-iptv-omcproxy", "zte-iptv-msd",
    "luci-app-prism", "luci-app-flowproxy", "mcfast", "luci-app-lumen",
    "luci-app-zmesh", "zmeshd", "zmeshd-ir", "zmesh-ctl",
    "luci-app-zte-audit", "zte-audit",
    # ZTE NPU Hardware SQM
    "luci-app-zte-sqm", "sqm-npu-policy", "npu-qos",
    # Firmware update
    "fwupdate", "luci-app-fwupdate",
    # Extra
    "openlist", "luci-app-openlist", "luci-app-wol", "luci-i18n-wol-zh-cn",
    "easytier", "luci-app-easytier",
]


def parse_manifest(path):
    pkgs = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            m = re.match(r"^([A-Za-z0-9_.+-]+)\s+-\s+(.+)$", line.strip())
            if m:
                pkgs[m.group(1)] = m.group(2).strip()
    return pkgs


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--upstream", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    pkgs = parse_manifest(args.manifest)
    lines = [
        f"基于 `{args.upstream}` 原生 ARM64 编译。",
        "",
        "## 已编入的插件（来自镜像 manifest）",
        "",
        "| 包 | 版本 |",
        "|---|---|",
    ]
    for p in KEY_PACKAGES:
        if p in pkgs:
            lines.append(f"| `{p}` | {pkgs[p]} |")
    missing = [p for p in KEY_PACKAGES if p not in pkgs]
    if missing:
        lines += ["", "## 未编入", "", ", ".join(f"`{p}`" for p in missing)]
    lines += [
        "",
        "## 文件",
        "",
        "- `*squashfs-sysupgrade*.bin`：网页 / sysupgrade 升级用完整固件",
        "- `*initramfs*.itb`：TTL / TFTP 内存引导救砖",
        "- `*.manifest`：镜像内全部软件包清单",
        "- `config.full`：构建使用的完整 `.config`",
        "- `SHA256SUMS.txt`：校验值",
        "",
        "刷机前请阅读上游 `docs/README.md` 的分区红线并备份原厂分区。",
    ]
    with open(args.out, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
