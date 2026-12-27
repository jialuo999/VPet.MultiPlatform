using Avalonia;
using Avalonia.Controls.Platform;
using Avalonia.Platform;
using Avalonia.Wayland;

namespace VPet_Simulator.MutiPlatform;

internal static class PetWindowPlatformFactory
{
    public static IWindowImpl CreatePetImpl()
    {
        var factory = AvaloniaLocator.Current.GetService<ILayerShellWindowFactory>();
        return factory?.TryCreateWindow(new LayerShellOptions
        {
            Layer = LayerShellLayer.Top,
            Anchor = LayerShellAnchor.Top | LayerShellAnchor.Left,
            ExclusiveZone = -1,
            KeyboardInteractivity = LayerShellKeyboardInteractivity.None,
            Width = 250,
            Height = 250,
            Namespace = "vpet",
        }) ?? PlatformManager.CreateWindow();
    }
}
