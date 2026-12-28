> **Fork 声明**
> 原仓库：[LorisYounger/VPet.MultiPlatform](https://github.com/LorisYounger/VPet.MultiPlatform)。本仓库为其 fork，主要改动为 Wayland `zwlr_layer_shell_v1` 分层窗口支持及鼠标穿透小标相关适配。
> 本 fork 构建：`git clone --recurse-submodules https://github.com/jialuo999/VPet.MultiPlatform.git`，安装 .NET 10 SDK 后运行 `./build.sh` 拉取固定提交的 [jialuo999/Avalonia](https://github.com/jialuo999/Avalonia) 源码，再执行 `dotnet build`。跨平台端通过 `ProjectReference` 直接编译该 Avalonia fork（MIT，保留原版权声明与 NOTICE），不依赖任何非官方 NuGet 包。
> 改用已有本地 Avalonia 源码树：`dotnet build VPet.MultiPlatform.slnx -p:AvaloniaSourceRoot=<本地 Avalonia 源码目录>`，无需用户级配置。
> 代码仍为 Apache License 2.0；内置官方桌宠动画与图片资源版权归虚拟主播模拟器制作组所有，使用和分发遵守本体仓库的动画版权声明与授权。
> 分割线以下为原仓库 README 原文，未作任何更改；本 fork 的构建与说明以本声明为准。

---

# VPet.MultiPlatform

简体中文 | [English](./README_en.md)

虚拟桌宠模拟器（VPet）的跨平台版本，基于 Avalonia 实现，支持 Windows、Linux 和 macOS。

游戏详细介绍、玩法说明和动画演示请见 [VPet 本体仓库](https://github.com/LorisYounger/VPet)。WPF 本体与官方基础资源由本体仓库维护，本仓库负责跨平台桌面端、跨平台设置工具以及统一的跨平台代码 MOD 接口。

获取虚拟桌宠模拟器：[Steam（免费）](https://store.steampowered.com/app/1920960/VPet) | 跨平台代码 MOD 开发包：[NuGet (VPet-Simulator.Unified)](https://www.nuget.org/packages/VPet-Simulator.Unified)

## 跨平台代码 MOD

跨平台版支持通过 `VPet-Simulator.Unified` 编写代码 MOD。只需编译一份 DLL，就能同时加载到支持 Unified 的 Windows 本体和跨平台版中。

* NuGet 开发包：[VPet-Simulator.Unified](https://www.nuget.org/packages/VPet-Simulator.Unified)
* 编写指南与示例：[VPet-Simulator.Unified/README.md](VPet-Simulator.Unified/README.md)

原有的 Windows 代码 MOD（基于 `MainPlugin` 和 `VPet-Simulator.Windows.Interface`）仅适用于 Windows WPF 本体。

## 软件结构

* **VPet-Simulator.MutiPlatform**：Avalonia 跨平台桌面端主程序，包含主窗体、托盘、联机访客、MOD 管理与各类设置窗口
* **VPet-Simulator.Core.MutiPlatform**：跨平台桌宠显示与动画核心（Avalonia 控件、PNG/APNG 动画播放、工具栏、消息栏、工作时钟等）
* **VPet-Simulator.Core.Base**：与界面框架无关的基础核心逻辑与接口定义
* **VPet-Simulator.Unified**：跨平台代码 MOD 接口包
* **VPet.Solution.MultiPlatform**：跨平台设置与存档管理工具
* **VPet**：指向本体仓库的 Git 子模块，构建时复用本体共享源码与官方基础资源（`mod/0000_core`）

## 构建与运行

需要安装 Git 和 .NET 10 SDK：

```bash
git clone https://github.com/LorisYounger/VPet.MultiPlatform.git
cd VPet.MultiPlatform
dotnet build
dotnet run --no-build --project VPet-Simulator.MutiPlatform
```

首次构建会自动拉取 `VPet` 子模块，并将官方桌宠资源复制到输出目录的 `mod/0000_core`（约 1 GB）。也可以在克隆或拉取时加上 `--recurse-submodules` 同步子模块。

设置与存档管理工具包含在默认构建中，可直接运行：

```bash
dotnet run --no-build --project VPet.Solution.MultiPlatform
```

更多运行参数、Linux（X11 / Wayland）和 macOS 平台差异及发布命令，见 [跨平台运行说明](VPet-Simulator.MutiPlatform/README.md)。

### 与本地本体仓库联调

如果本地已有 VPet 本体仓库并需要同时开发，可将本仓库放在本体仓库根目录下，或在构建时传入 `-p:VPetRoot="本体仓库绝对路径"`，构建会直接使用本地本体源码。

构建完成后，将本体的 `VPet-Simulator.Windows/mod` 链接到输出目录即可：

* **Windows**：以管理员身份运行 `.\VPet-Simulator.MutiPlatform\mklink.bat "本体仓库绝对路径"`
* **Linux / macOS**：在输出目录创建指向本体 `VPet-Simulator.Windows/mod` 的 `mod` 符号链接

## 参与开发与反馈

欢迎参与跨平台版本的开发或提交反馈。计划添加新功能时，请先发 [Issue](https://github.com/LorisYounger/VPet.MultiPlatform/issues) 或[邮件联系](mailto:zoujin.dev@exlb.org)确认方向，以免提交时因不合适造成返工；修复 BUG 可直接提 PR。一般性的功能扩展推荐通过代码插件 MOD 实现。

反馈与交流渠道与本体一致：Steam 商店评论/社区、GitHub Issue、虚拟主播模拟器贴吧、虚拟桌宠模拟器 MODDer 群（907101442）或邮件 [service@exlb.net](mailto:service@exlb.net)。

## 开源协议与版权声明

本仓库代码采用 [Apache License 2.0](LICENSE) 开源协议。

内置的官方桌宠动画与图片资源版权归 [虚拟主播模拟器制作组](https://www.exlb.net/VUP-Simulator) 所有，使用和分发请遵守本体仓库的 [动画版权声明与授权](https://github.com/LorisYounger/VPet#%E5%8A%A8%E7%94%BB%E7%89%88%E6%9D%83%E5%A3%B0%E6%98%8E%E4%B8%8E%E6%8E%88%E6%9D%83)。
