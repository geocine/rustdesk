#!/usr/bin/env bash
set -euo pipefail

# Ensure Flutter/Rust are on PATH
export PATH="/c/src/flutter/bin:$HOME/.cargo/bin:/c/ProgramData/miniconda3:/c/ProgramData/miniconda3/Scripts:$PATH"
export VCPKG_ROOT=/c/vcpkg
export LIBCLANG_PATH=/c/LLVM/bin

# Add NuGet and MSBuild to PATH for MSI step
NUGET_DIR="/c/Tools/nuget"
MSBUILD_DIR="/c/Program Files/Microsoft Visual Studio/2022/Professional/MSBuild/Current/Bin"
export PATH="$NUGET_DIR:$MSBUILD_DIR:$PATH"

# Build Flutter release without portable pack
python build.py --flutter --skip-portable-pack

# Portable installer (use python, not python3)
cd libs/portable
python generate.py -f ../../flutter/build/windows/x64/runner/Release -o . -e ../../flutter/build/windows/x64/runner/Release/rustdesk.exe
cd ../..

# Rename portable output using Cargo.toml version
VERSION=$(python -c "import re;print(re.search(r'^version\s*=\s*\"([^\"]+)\"', open('Cargo.toml').read(), re.M).group(1))")
if [ -f target/release/rustdesk-portable-packer.exe ]; then
  mv -f target/release/rustdesk-portable-packer.exe "rustdesk-${VERSION}-install.exe"
  echo "Portable installer: rustdesk-${VERSION}-install.exe"
else
  echo "Portable packer exe not found; skipping rename"
fi

# MSI installer
NUGET_EXE="$NUGET_DIR/nuget.exe"
MSBUILD_EXE="$MSBUILD_DIR/MSBuild.exe"
if [ -f "$NUGET_EXE" ] && [ -f "$MSBUILD_EXE" ]; then
  rm -rf rustdesk
  cp -r flutter/build/windows/x64/runner/Release rustdesk
  DIST_DIR="$(pwd)/rustdesk"
  DIST_DIR_WIN=$(cygpath -w "$DIST_DIR")
  python res/msi/preprocess.py --arp -d "$DIST_DIR_WIN"
  "$NUGET_EXE" restore res/msi/msi.sln
  "$MSBUILD_EXE" res/msi/msi.sln -p:Configuration=Release -p:Platform=x64
  MSI_PATH=""
  for candidate in res/msi/Package/bin/x64/Release/en-us/Package.msi res/msi/Package/bin/x64/Release/*.msi res/msi/Package/bin/Release/*.msi res/msi/Package/bin/x64/Release/Package.msi; do
    if [ -f "$candidate" ]; then
      MSI_PATH="$candidate"
      break
    fi
  done
  if [ -n "$MSI_PATH" ]; then
    cp -f "$MSI_PATH" "rustdesk-${VERSION}-x64.msi"
    echo "MSI installer: rustdesk-${VERSION}-x64.msi"
  else
    echo "MSI output not found; check res/msi/Package/bin"
  fi
else
  echo "Skipping MSI build: nuget.exe or MSBuild.exe not found"
fi
