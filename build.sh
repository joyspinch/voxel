#!/usr/bin/env bash
# macOS/Linux 构建：./build.sh [zanc 额外参数]  → build/mac/voxel
# 真 3D 必须走 GPU(gl) 后端；程序内 Canvas.SetBackend(1)，不调用 Kit.Boot（它会强制 CPU 后端）。
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$(cd "$(dirname "$0")" && while [ "$PWD" != "/" ] && [ ! -d "$PWD/zan-lang" ]; do cd ..; done; [ -d "$PWD/zan-lang" ] && echo "$PWD/zan-lang" || echo "$HOME/Desktop/zan-lang")}"
ZAN_PACKAGES_DIR="${ZAN_PACKAGES_DIR:-$(dirname "$ZAN_HOME")/zan-packages-split}"
ZAN_PKG_ARGS=()
[ -d "$ZAN_PACKAGES_DIR" ] && ZAN_PKG_ARGS=(--pkg-dir "$ZAN_PACKAGES_DIR")
OUT="${OUT:-build/mac/voxel}"
mkdir -p "$(dirname "$OUT")"
# 注意：不要 --embed client/data（目录为空会报 "matched no readable file"，这就是之前 Mac 上那 1 个编译错误）
# 多语言：把 lang/*.json 打包成 client/src/LangData.zan
python3 ../tools/lang.py gen client/src
LOG="$(mktemp)"
set +e
rm -f "$OUT"   # 先删旧产物：编译失败时 test -x 才能报错，不会误用旧二进制
"$ZAN_HOME/build/zanc" client/src ../common/kit ../common/platform/src --auto-stdlib --package-project "$ZAN_HOME" "${ZAN_PKG_ARGS[@]}" --publish --no-strict-null --link-mode static "$@" -o "$OUT" >"$LOG" 2>&1
RC=$?
set -e
grep -v -E "debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|static-driver library|retained 0 html" "$LOG" || true
rm -f "$LOG"
[ $RC -eq 0 ] && test -x "$OUT"
