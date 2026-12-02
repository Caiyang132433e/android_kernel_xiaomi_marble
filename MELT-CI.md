# Melt Kernel CI (marble / marblein)

本仓库是 [Pzqqt/android_kernel_xiaomi_marble](https://github.com/Pzqqt/android_kernel_xiaomi_marble) 的 fork，
在 **melt-rebase** 分支上增加了 GitHub Actions 工作流，用于从源码编译 Melt 内核并打包成可刷入的
AnyKernel3 zip。

## 工作流

- 文件：`.github/workflows/build-melt.yml`
- 编译脚本：`ci/build.sh`
- 刷机脚本：`ci/anykernel.sh`

触发方式：

1. 手动：Actions → **Build Melt Kernel (marble)** → **Run workflow**，
   可填写版本标签（默认 `v5.3-ci`，只影响内核版本号和 zip 文件名）。
2. 推送：修改 `.github/workflows/build-melt.yml` 或 `ci/` 下的文件时自动触发。

每次运行会：

1. 使用 **Slim LLVM 23.1.7**（与作者 Bouquet CI 相同的编译器）编译 `marble_defconfig` 的 `Image`；
2. 运行 `KMI_function_symbols_test.py` 校验内核导出的 KMI 符号 CRC 与
   `android/abi_gki_aarch64.xml` 是否一致；
3. 以 `Pzqqt/AnyKernel3` 的 `Marble-Melt` 分支为模板打包；
4. 上传 artifact（**不创建 Release**，仅供自己下载使用）。

## 产物说明

`Melt-Kernel-marble-<version>.zip` 是 AnyKernel3 刷机包，包含：

- 本次编译的 `Image`（Melt 内核）
- 作者 AnyKernel3 的刷机脚本与工具

**不包含** dtb/dtbo 和 vendor 内核模块，它们保留设备上原厂的版本。内核按 GKI 规范编译，
KMI 符号 CRC 与 ABI 一致，因此 HyperOS 原厂的 vendor 模块可以继续加载。

## 刷入方法

1. 解锁 bootloader，确认设备为 `marble`（Redmi Note 12 Turbo）或 `marblein`（Poco F5）；
2. 使用 TWRP / OrangeFox 刷入 zip，或在 KernelSU 管理器中刷入；
3. 首次开机会比较慢；刷机前建议先备份 boot 分区。

## 注意事项

- 只替换 boot 分区的内核 Image，不改 ramdisk；已有的 Magisk / KernelSU LKM 补丁会保留。
- 未内置 KernelSU；需要 root 可以之后用 KernelSU 官方的 LKM 方式安装。
- 如果刷入后无法开机，用备份的 boot.img 恢复，或在 fastboot 下刷回原厂 boot。
- 上游更新后：在 GitHub 上 **Sync fork**，再手动运行一次 workflow 即可。
- 本仓库仅作个人自用，CI 只上传 artifact，不发布 Release。
