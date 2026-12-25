using Avalonia.Controls.Platform;
using Avalonia.Platform;
using Avalonia.Threading;
using Avalonia.Wayland;

namespace VPet_Simulator.MutiPlatform;

internal static class PetWindowPlatformFactory
{
    // 所有宠物身体窗口共用同一个平台实现选择策略。
    public static IWindowImpl CreatePetImpl(string identity)
    {
        Dispatcher.UIThread.VerifyAccess();
        IWindowImpl impl;
        if (Program.UseNativeWayland && WaylandLayerShell.IsSupported)
        {
            impl = WaylandLayerShell.CreateWindowImpl(new LayerShellOptions
            {
                Layer = LayerShellLayer.Top,
                Anchor = LayerShellAnchor.Top | LayerShellAnchor.Left,
                ExclusiveZone = -1,
                KeyboardInteractivity = LayerShellKeyboardInteractivity.None,
                Width = 250,
                Height = 250,
                Namespace = "vpet",
            });
        }
        else
        {
            impl = PlatformManager.CreateWindow();
        }

        MainWindow.Log($"创建宠物窗口 标识={identity} 原生Wayland={Program.UseNativeWayland} "
            + $"支持LayerShell={WaylandLayerShell.IsSupported} 实现={impl.GetType().FullName} "
            + $"Layer定位={impl.TryGetFeature(typeof(IWaylandLayerPositioningFeature)) is IWaylandLayerPositioningFeature}");
        return impl;
    }
}
