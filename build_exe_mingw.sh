#!/usr/bin/env bash
set -euo pipefail

arch="${1:-x86}"

case "${arch}" in
  x86)
    config_m32="CONFIG_M32=y"
    expected_msystem="MINGW32"
    cc="i686-w64-mingw32-gcc"
    ;;
  x64)
    config_m32=""
    expected_msystem="MINGW64"
    cc="x86_64-w64-mingw32-gcc"
    ;;
  *)
    echo "Unknown arch: ${arch}. Use x86 or x64." >&2
    exit 1
    ;;
esac

if [[ -n "${MSYSTEM:-}" && "${MSYSTEM}" != "${expected_msystem}" ]]; then
  echo "Warning: MSYSTEM=${MSYSTEM}, expected ${expected_msystem} for ${arch}." >&2
  echo "If the build fails, use the matching MSYS2 shell." >&2
fi

if ! command -v "${cc}" >/dev/null 2>&1; then
  echo "Error: ${cc} not found in PATH." >&2
  exit 1
fi

if command -v gcc >/dev/null 2>&1; then
  host_cc="gcc"
elif command -v clang >/dev/null 2>&1; then
  host_cc="clang"
else
  echo "Error: host compiler (gcc or clang) not found in PATH." >&2
  echo "Install a host compiler for building host-qjsc." >&2
  exit 1
fi

outdir="dist/${arch}/bin"
mkdir -p "${outdir}"

make clean
mkdir -p .obj .obj/examples .obj/tests
# Build host-qjsc without MinGW runtime flags (host linker does not have libwinpthread).
make host-qjsc CONFIG_WIN32=y ${config_m32} LDFLAGS="" HOST_CC="${host_cc}"
# Build Windows exes with static MinGW runtime.
make qjs.exe qjsc.exe run-test262.exe CONFIG_WIN32=y ${config_m32} \
  LDFLAGS="-static-libgcc" \
  LIBS="-lm -Wl,-Bstatic -lwinpthread -Wl,-Bdynamic"

mv -f qjs.exe "${outdir}/qjs.exe"
mv -f qjsc.exe "${outdir}/qjsc.exe"
mv -f run-test262.exe "${outdir}/run-test262.exe"

echo "Generated ${outdir}/qjs.exe, ${outdir}/qjsc.exe, ${outdir}/run-test262.exe"
