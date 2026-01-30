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

outdir="dist/${arch}"
mkdir -p "${outdir}"

make clean
make libquickjs.a CONFIG_WIN32=y ${config_m32}

# Link runtime statically so libquickjs.dll does not require libwinpthread/libgcc_s at runtime.
${cc} -shared -o "${outdir}/libquickjs.dll" \
  -Wl,--whole-archive libquickjs.a -Wl,--no-whole-archive \
  -Wl,-Bstatic -lwinpthread -Wl,-Bdynamic \
  -lm -static-libgcc

if command -v gendef >/dev/null 2>&1; then
  gendef "${outdir}/libquickjs.dll" > "${outdir}/libquickjs.def"
elif command -v pexports >/dev/null 2>&1; then
  pexports "${outdir}/libquickjs.dll" | grep -v '\.' > "${outdir}/libquickjs.def"
else
  echo "Error: gendef or pexports not found." >&2
  echo "Install one of them (e.g. 'pacman -S mingw-w64-x86_64-tools')." >&2
  exit 1
fi

if ! grep -qi '^LIBRARY ' "${outdir}/libquickjs.def"; then
  tmp="$(mktemp)"
  echo "LIBRARY libquickjs.dll" > "${tmp}"
  cat "${outdir}/libquickjs.def" >> "${tmp}"
  mv "${tmp}" "${outdir}/libquickjs.def"
fi

mv libquickjs.a "${outdir}/libquickjs.a"

echo "Generated ${outdir}/libquickjs.dll, ${outdir}/libquickjs.def, ${outdir}/libquickjs.a"
