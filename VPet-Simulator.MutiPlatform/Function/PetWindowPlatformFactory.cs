using Avalonia;
using Avalonia.Controls.Platform;
using Avalonia.Platform;
using Avalonia.Wayland;

namespace VPet_Simulator.MutiPlatform;

internal static class PetWindowPlatformFactory
{
    public static IWindowImpl CreatePetImpl() => CreateLayerOrNormal(new LayerShellOptions
    {
        Layer = LayerShellLayer.Top,
        Anchor = LayerShellAnchor.Top | LayerShellAnchor.Left,
        ExclusiveZone = -1,
        KeyboardInteractivity = LayerShellKeyboardInteractivity.None,
        Width = 250,
        Height = 250,
        Namespace = "vpet",
    });

    public static IWindowImpl CreateHelperImpl(double width, double height) => CreateLayerOrNormal(new LayerShellOptions
    {
        Layer = LayerShellLayer.Overlay,
        Anchor = LayerShellAnchor.Top | LayerShellAnchor.Left,
        ExclusiveZone = -1,
        KeyboardInteractivity = LayerShellKeyboardInteractivity.None,
        Width = width,
        Height = height,
        Namespace = "vpet-helper",
    });

    private static IWindowImpl CreateLayerOrNormal(LayerShellOptions options)
    {
        var factory = AvaloniaLocator.Current.GetService<ILayerShellWindowFactory>();
        return factory?.TryCreateWindow(options) ?? PlatformManager.CreateWindow();
    }
}
