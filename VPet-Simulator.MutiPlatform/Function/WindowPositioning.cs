using Avalonia;
using Avalonia.Controls;
using Avalonia.Wayland;
using System;

namespace VPet_Simulator.MutiPlatform;

/// <summary>窗口坐标必须成对提交；X11 的 Position 在 ConfigureNotify 到达前仍然是旧值。</summary>
internal static class WindowPositioning
{
    // 同时存在 DISPLAY 和 WAYLAND_DISPLAY 时也必须按实际窗口后端判断。
    public static bool CanPosition(Window window) => !OperatingSystem.IsLinux()
        || window.TryGetPlatformHandle()?.HandleDescriptor == "XID"
        || window.PlatformImpl?.TryGetFeature(typeof(IWaylandLayerPositioningFeature))
            is IWaylandLayerPositioningFeature;

   // niri 的 layer 窗口在隐式鼠标抓取中保持按下时的输入坐标原点。
    public static bool UseGrabRelativeWindowDrag(Window window) =>
        window.PlatformImpl?.TryGetFeature(typeof(IWaylandLayerPositioningFeature)) is IWaylandLayerPositioningFeature
        && Array.Exists((Environment.GetEnvironmentVariable("XDG_CURRENT_DESKTOP") ?? "").Split(':'),
            name => string.Equals(name, "niri", StringComparison.OrdinalIgnoreCase));

    // 使用逻辑像素定位的窗口合成器，如niri时，在 SetPosition 时不乘 Scaling 倍率
    private static double EffectiveScaling(Window window, double scaling) =>
        window.PlatformImpl?.TryGetFeature(typeof(IWaylandLayerPositioningFeature))
            is IWaylandLayerPositioningFeature ? 1 : scaling;

    public static void SetPosition(Window window, double left, double top, double scaling)
    {
        if (CanPosition(window))
        {
            var s = EffectiveScaling(window, scaling);
            window.Position = new PixelPoint((int)Math.Round(left * s), (int)Math.Round(top * s));
        }
    }

    public static void MoveBy(Window window, double x, double y, double scaling)
    {
        var s = EffectiveScaling(window, scaling);
        var position = window.Position;
        window.Position = new PixelPoint(
            (int)Math.Round(position.X + x * s),
            (int)Math.Round(position.Y + y * s));
    }
}
