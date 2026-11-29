#!/usr/bin/env bash
# 无头冒烟：生成浮岛 → 校验工地/射线 → 自动建完全部 6 个委托 → 存读档往返，打印 VX_SMOKE_OK。
set -euo pipefail
cd "$(dirname "$0")/../.."
TMPHOME="$(mktemp -d)"
HOME="$TMPHOME" KIT_MUTE=1 VX_SMOKE=1 ./build/mac/voxel 2>&1 | grep -v UNSUPPORTED || true
rm -rf "$TMPHOME"
