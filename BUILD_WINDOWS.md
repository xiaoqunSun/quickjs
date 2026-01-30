# Windows 下构建 QuickJS（DLL/.lib/EXE）

本仓库提供脚本，便于在 WSL 中构建 Windows 产物。

## 依赖（WSL）

- `make`
- MinGW-w64 交叉编译器：
  - x86: `i686-w64-mingw32-gcc`
  - x64: `x86_64-w64-mingw32-gcc`
- `gendef`（或 `pexports`）用于生成 `.def`
- 宿主编译器（`gcc` 或 `clang`）用于构建 `host-qjsc`（生成 EXE 时需要）
  - 脚本会优先使用 `gcc`，若没有则自动使用 `clang`

## 生成 DLL + DEF（默认 x86）

```bash
./build_dll_mingw.sh
```

x64：
```bash
./build_dll_mingw.sh x64
```

输出：
- `dist/<arch>/libquickjs.dll`
- `dist/<arch>/libquickjs.def`
- `dist/<arch>/libquickjs.a`
默认使用静态运行时链接，因此 **只需要分发 `libquickjs.dll`**，不再依赖 `libwinpthread-1.dll` / `libgcc_s_*.dll`。

## 生成 MSVC 导入库（.lib）

在 **VS 2022 Developer Command Prompt** 中执行：

```bat
build_lib_msvc.bat x86
```

x64：
```bat
build_lib_msvc.bat x64
```

输出：
- `dist/<arch>/libquickjs.lib`

## 生成 Windows 可执行文件（qjs/qjsc/run-test262）

```bash
./build_exe_mingw.sh
```

x64：
```bash
./build_exe_mingw.sh x64
```

输出：
- `dist/<arch>/bin/qjs.exe`
- `dist/<arch>/bin/qjsc.exe`
- `dist/<arch>/bin/run-test262.exe`
脚本默认静态链接运行时，因此 **exe 不再依赖 `libwinpthread-1.dll` / `libgcc_s_*.dll`**。
若系统只有 `clang`，脚本会自动设置 `HOST_CC=clang` 来构建 `host-qjsc`。

## VS 2022 工程里怎么用

- 头文件目录：`E:\quickjs`
- Linker → Additional Library Directories：`E:\quickjs\dist\x86`
- Linker → Additional Dependencies：`libquickjs.lib`
- 运行时把 `libquickjs.dll` 放到你的 exe 同目录（或加入 PATH）
