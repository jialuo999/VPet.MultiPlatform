> **Fork notice**
> Original repository: [LorisYounger/VPet.MultiPlatform](https://github.com/LorisYounger/VPet.MultiPlatform). This repository is a fork; the main changes are `zwlr_layer_shell_v1` layer-surface support on Wayland and the click-through helper marker adjustments.
> Build this fork: `git clone --recurse-submodules https://github.com/jialuo999/VPet.MultiPlatform.git`, install the .NET 10 SDK, run `./build.sh` to fetch a pinned revision of the [jialuo999/Avalonia](https://github.com/jialuo999/Avalonia) source, then `dotnet build`. The desktop app compiles that Avalonia fork directly via project references (MIT, original copyright notice and NOTICE preserved); no unofficial NuGet packages are needed.
> To use an existing local Avalonia checkout: `dotnet build VPet.MultiPlatform.slnx -p:AvaloniaSourceRoot=<local Avalonia source dir>`. No user-level configuration needed.
> The source code remains Apache License 2.0; the bundled official pet animations and image assets belong to the VUP-Simulator team and are subject to the animation copyright terms in the main repository.
> Everything below the rule is the original upstream README, unmodified; this notice is authoritative for building this fork.

---

# VPet.MultiPlatform

[简体中文](./README.md) | English

The cross-platform version of VPet Simulator (VPet), built with Avalonia for Windows, Linux, and macOS.

For full game details, features, and animation previews, see the [main VPet repository](https://github.com/LorisYounger/VPet/blob/main/README_en.md). The Windows WPF version and official base assets are maintained there, while this repository maintains the Avalonia desktop app, cross-platform settings tool, and unified cross-platform code mod API.

Get VPet Simulator: [on Steam (Free)](https://store.steampowered.com/app/1920960/VPet) | Cross-platform code mod SDK: [NuGet (VPet-Simulator.Unified)](https://www.nuget.org/packages/VPet-Simulator.Unified)

## Cross-Platform Code Mods

The cross-platform version supports code mods built with `VPet-Simulator.Unified`. Compile a single DLL and load it in both Unified-enabled Windows VPet and the cross-platform version.

* NuGet package: [VPet-Simulator.Unified](https://www.nuget.org/packages/VPet-Simulator.Unified)
* Developer guide & example: [VPet-Simulator.Unified/README.md](VPet-Simulator.Unified/README.md) (Chinese)

Legacy Windows code mods (based on `MainPlugin` and `VPet-Simulator.Windows.Interface`) remain Windows WPF only.

## Software Architecture

* **VPet-Simulator.MutiPlatform**: Cross-platform Avalonia desktop app, including the main window, system tray, multiplayer guests, mod management, and settings windows
* **VPet-Simulator.Core.MutiPlatform**: Cross-platform display and animation core (Avalonia controls, PNG/APNG animation playback, toolbar, message bar, work timer, etc.)
* **VPet-Simulator.Core.Base**: UI-framework-agnostic core logic and interface definitions
* **VPet-Simulator.Unified**: Cross-platform code mod API package
* **VPet.Solution.MultiPlatform**: Cross-platform settings and save management tool
* **VPet**: Git submodule pointing to the main repository, providing shared source files and official base assets (`mod/0000_core`) during build

## Build and Run

Requires Git and the .NET 10 SDK:

```bash
git clone https://github.com/LorisYounger/VPet.MultiPlatform.git
cd VPet.MultiPlatform
dotnet build
dotnet run --no-build --project VPet-Simulator.MutiPlatform
```

The first build automatically pulls the `VPet` submodule and copies official pet assets to `mod/0000_core` in the output directory (~1 GB). You can also pass `--recurse-submodules` when cloning or pulling to sync the submodule directly.

The settings and save management tool is included in the default build:

```bash
dotnet run --no-build --project VPet.Solution.MultiPlatform
```

For command-line options, Linux (X11 / Wayland) and macOS platform notes, and publish commands, see [VPet-Simulator.MutiPlatform/README.md](VPet-Simulator.MutiPlatform/README.md) (Chinese).

### Developing Alongside a Local Main Repository

If you already have the main `VPet` repository locally and want to develop both together, clone this repository inside the main repository root or pass `-p:VPetRoot="<absolute path to VPet>"` when building to compile directly against the local source.

After building, link `VPet-Simulator.Windows/mod` from the main repository into the build output directory:

* **Windows**: Run `.\VPet-Simulator.MutiPlatform\mklink.bat "<absolute path to VPet>"` as administrator
* **Linux / macOS**: Create a `mod` symlink in the output directory pointing to `VPet-Simulator.Windows/mod` in the main repository

## Contributing and Feedback

Contributions and feedback are welcome. If you plan to add a new feature, please open an [Issue](https://github.com/LorisYounger/VPet.MultiPlatform/issues) or [email me](mailto:zoujin.dev@exlb.org) first to make sure it fits the project and avoid wasted effort. For bug fixes, feel free to submit a pull request directly. General feature extensions are best implemented as code plugin mods.

You can also share feedback via Steam reviews/community, GitHub Issues, or by email at [service@exlb.net](mailto:service@exlb.net).

## License and Copyright

This repository's source code is licensed under the [Apache License 2.0](LICENSE).

The bundled official pet animations and image assets belong to [the VUP-Simulator team](https://www.exlb.net/VUP-Simulator). Use and distribution must follow the [Animation copyright notice and authorization terms](https://github.com/LorisYounger/VPet/blob/main/README_en.md#animation-copyright-notice-and-authorization-terms) in the main repository.
