#!/usr/bin/env bash
# Build ZWRT for ZTE ZXHN F7005MV3 from upstream fxfall/ZWRT with:
#   - NARIO520 "full" plugin set (13 packages)
#   - OpenList, WOL, EasyTier
# All upstream source stays untouched; only .config is written and EasyTier
# package tree is injected into package/easytier-upstream.
set -euo pipefail

CONFIG_DIR="${CONFIG_DIR:?set CONFIG_DIR to the config/ directory of this repo}"
DEVICE="${DEVICE:-zte_f7005mv3}"

cd "${ZWRT_DIR:-ZWRT}"

echo "=== Upstream commit ==="
git log -1 --format='%h %ad %s' --date=iso

echo "=== Update & install feeds ==="
./scripts/feeds update -a
./scripts/feeds install -a

echo "=== Assemble .config ==="
cat "$CONFIG_DIR/base.config" \
    "$CONFIG_DIR/full-plugins.config" \
    "$CONFIG_DIR/extra-packages.config" > .config

CRITICAL=(
  CONFIG_TARGET_zte_zx279133_DEVICE_${DEVICE}
  CONFIG_DEVEL
  CONFIG_CCACHE
  CONFIG_BPF_TOOLCHAIN_HOST
  CONFIG_TARGET_ROOTFS_INITRAMFS
  CONFIG_PACKAGE_luci-app-zte-iptv
  CONFIG_PACKAGE_zte-iptv-omcproxy
  CONFIG_PACKAGE_zte-iptv-msd
  CONFIG_PACKAGE_luci-app-prism
  CONFIG_PACKAGE_luci-app-flowproxy
  CONFIG_PACKAGE_mcfast
  CONFIG_PACKAGE_luci-app-lumen
  CONFIG_PACKAGE_luci-app-zmesh
  CONFIG_PACKAGE_zmeshd
  CONFIG_PACKAGE_zmeshd-ir
  CONFIG_PACKAGE_zmesh-ctl
  CONFIG_PACKAGE_luci-app-zte-audit
  CONFIG_PACKAGE_zte-audit
  CONFIG_PACKAGE_openlist
  CONFIG_PACKAGE_luci-app-openlist
  CONFIG_PACKAGE_luci-app-wol
  CONFIG_PACKAGE_easytier
  CONFIG_PACKAGE_luci-app-easytier
)

check_config() {
  local fail=0 sym
  for sym in "${CRITICAL[@]}"; do
    if grep -qx "${sym}=y" .config; then
      echo "OK   ${sym}"
    else
      echo "MISS ${sym}"
      fail=1
    fi
  done
  if grep -qx 'CONFIG_USE_LLVM_BUILD=y' .config; then
    echo "BAD  CONFIG_USE_LLVM_BUILD=y (host LLVM not selected)"
    fail=1
  fi
  return "$fail"
}

make defconfig 2>&1 | tee defconfig.log
if ! check_config; then
  echo "=== Retry defconfig with appended config ==="
  cat "$CONFIG_DIR/base.config" \
      "$CONFIG_DIR/full-plugins.config" \
      "$CONFIG_DIR/extra-packages.config" >> .config
  make defconfig 2>&1 | tee -a defconfig.log
  check_config
fi

echo "=== Download sources ==="
make -j"$(nproc)" download

echo "=== Build ==="
make -j"$(nproc)" 2>&1 | tee build.log

echo "=== Collect artifacts ==="
mkdir -p "$GITHUB_WORKSPACE/out" 2>/dev/null || mkdir -p ./out
OUT_DIR="${GITHUB_WORKSPACE:-$PWD}/out"
BIN_DIR="bin/targets/zte/zx279133"
cp -v "$BIN_DIR"/*f7005mv3*squashfs-sysupgrade*.bin "$OUT_DIR"/
cp -v "$BIN_DIR"/*f7005mv3*initramfs*.itb "$OUT_DIR"/ || true
cp -v "$BIN_DIR"/*f7005mv3*.manifest "$OUT_DIR"/
cp -v .config "$OUT_DIR"/config.full
cp -v build.log "$OUT_DIR"/ 2>/dev/null || true
(cd "$OUT_DIR" && sha256sum * > SHA256SUMS.txt)
echo "=== Done ==="
ls -lh "$OUT_DIR"
