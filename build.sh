#!/usr/bin/env bash
# 构建 Lean 工程与教程站点
set -euo pipefail
cd "$(dirname "$0")"

echo "==> 编译 Lean 工程"
lake build

echo "==> 生成站点"
python3 tools/build_site.py
