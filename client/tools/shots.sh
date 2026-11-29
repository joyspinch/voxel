#!/usr/bin/env bash
# 截图自测：脚本化走一遍主要画面，逐张截图到 shots/（存档写临时 HOME，不污染玩家存档）。
# - 默认：离屏回读（KIT_OFFSCREEN=1）——在 Start 里同步跑完巡检，每张图手动往主 GL 画布画一帧，
#   WritePixels 回读成 .zpx，再用 tools/mac/zpx2png.py 转 PNG（无窗口标题栏）。不依赖窗口可见，屏幕锁定也能跑，几秒完成。
# - SHOTS_WINDOW=1：真实窗口 + Kit.Snap.Window 截窗口（含标题栏）。要求屏幕解锁且游戏窗口不被遮挡，
#   否则宿主不出帧、巡检会卡住。
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT="${1:-$PWD/shots}"
mkdir -p "$OUT"
TMPHOME="$(mktemp -d)"
if [ "${SHOTS_WINDOW:-0}" != 1 ]; then
  HOME="$TMPHOME" KIT_MUTE=1 KIT_OFFSCREEN=1 VX_TOUR="$OUT" ./build/mac/voxel 2>&1 | grep -v -E "UNSUPPORTED|^offshot" || true
  python3 ../tools/mac/zpx2png.py "$OUT"/*.zpx >/dev/null && rm -f "$OUT"/*.zpx
else
  HOME="$TMPHOME" KIT_MUTE=1 VX_TOUR="$OUT" ./build/mac/voxel 2>&1 | grep -v UNSUPPORTED || true
fi
rm -rf "$TMPHOME"
ls "$OUT"
