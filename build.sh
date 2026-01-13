#!/usr/bin/env bash
set -euo pipefail

# Ensure Flutter/Rust are on PATH
export PATH="/c/src/flutter/bin:$HOME/.cargo/bin:/c/ProgramData/miniconda3:/c/ProgramData/miniconda3/Scripts:$PATH"

# Required build env
export VCPKG_ROOT=/c/vcpkg
export LIBCLANG_PATH=/c/LLVM/bin

# Build Flutter desktop (Release) without portable pack
python build.py --flutter --skip-portable-pack
