using Avalonia;
using Avalonia.Controls;
using Avalonia.Controls.Platform;
using Avalonia.Controls.Primitives;
using Avalonia.Controls.Templates;
using Avalonia.Input;
using Avalonia.Interactivity;
using Avalonia.Layout;
using Avalonia.Media;
using Avalonia.Platform;
using Avalonia.Styling;
using Avalonia.Threading;
using System;

namespace VPet_Simulator.Core.MutiPlatform.Display.Shell;

/// <summary>
/// 桌宠各功能窗口的外壳
/// </summary>
/// <remarks>各平台共用 ResourceStyle.axaml 中的标题栏模板。窗口属性控制标题栏配色和按钮。</remarks>
public partial class VPetWindow : Window
{
    /// <summary>
    /// 标题栏按钮组合, 对应 WindowXCaption.Buttons
    /// </summary>
    public enum CaptionButtonsType
    {
        None,
        Close,
        MinimizeClose,
        MaximizeClose,
        All,
    }

    public static readonly StyledProperty<IBrush?> CaptionBackgroundProperty =
        AvaloniaProperty.Register<VPetWindow, IBrush?>(nameof(CaptionBackground));
    public static readonly StyledProperty<IBrush?> CaptionForegroundProperty =
        AvaloniaProperty.Register<VPetWindow, IBrush?>(nameof(CaptionForeground));
    public static readonly StyledProperty<double> CaptionHeightProperty =
        AvaloniaProperty.Register<VPetWindow, double>(nameof(CaptionHeight), 30);
    public static readonly StyledProperty<CaptionButtonsType> CaptionButtonsProperty =
        AvaloniaProperty.Register<VPetWindow, CaptionButtonsType>(nameof(CaptionButtons), CaptionButtonsType.All);
    public static readonly StyledProperty<IDataTemplate?> CaptionHeaderTemplateProperty =
        AvaloniaProperty.Register<VPetWindow, IDataTemplate?>(nameof(CaptionHeaderTemplate));
    public static readonly StyledProperty<Color> CaptionShadowColorProperty =
        AvaloniaProperty.Register<VPetWindow, Color>(nameof(CaptionShadowColor), Colors.Transparent);
    public static readonly StyledProperty<object?> OverlayerProperty =
        AvaloniaProperty.Register<VPetWindow, object?>(nameof(Overlayer));
    public static readonly StyledProperty<bool> IsOverlayerVisibleProperty =
        AvaloniaProperty.Register<VPetWindow, bool>(nameof(IsOverlayerVisible));
    public static readonly StyledProperty<bool> IsMaskVisibleProperty =
        AvaloniaProperty.Register<VPetWindow, bool>(nameof(IsMaskVisible));
    public static readonly StyledProperty<IBrush?> MaskBrushProperty =
        AvaloniaProperty.Register<VPetWindow, IBrush?>(nameof(MaskBrush));
    public static readonly StyledProperty<object?> ToastContentProperty =
        AvaloniaProperty.Register<VPetWindow, object?>(nameof(ToastContent));
    public static readonly StyledProperty<bool> IsToastVisibleProperty =
        AvaloniaProperty.Register<VPetWindow, bool>(nameof(IsToastVisible));
    public static readonly StyledProperty<ControlTheme?> CaptionCloseButtonThemeProperty =
        AvaloniaProperty.Register<VPetWindow, ControlTheme?>(nameof(CaptionCloseButtonTheme));
    public static readonly StyledProperty<ControlTheme?> CaptionMinimizeButtonThemeProperty =
        AvaloniaProperty.Register<VPetWindow, ControlTheme?>(nameof(CaptionMinimizeButtonTheme));
    public static readonly StyledProperty<ControlTheme?> CaptionMaximizeButtonThemeProperty =
        AvaloniaProperty.Register<VPetWindow, ControlTheme?>(nameof(CaptionMaximizeButtonTheme));

    /// <summary>
    /// 标题栏背景, 对应 WindowXCaption.Background
    /// </summary>
    public IBrush? CaptionBackground
    {
        get => GetValue(CaptionBackgroundProperty);
        set => SetValue(CaptionBackgroundProperty, value);
    }

    /// <summary>
    /// 标题栏前景, 对应 WindowXCaption.Foreground
    /// </summary>
    public IBrush? CaptionForeground
    {
        get => GetValue(CaptionForegroundProperty);
        set => SetValue(CaptionForegroundProperty, value);
    }

    /// <summary>
    /// 标题栏高度, 对应 WindowXCaption.Height
    /// </summary>
    public double CaptionHeight
    {
        get => GetValue(CaptionHeightProperty);
        set => SetValue(CaptionHeightProperty, value);
    }

    /// <summary>
    /// 标题栏按钮, 对应 WindowXCaption.Buttons
    /// </summary>
    public CaptionButtonsType CaptionButtons
    {
        get => GetValue(CaptionButtonsProperty);
        set => SetValue(CaptionButtonsProperty, value);
    }

    /// <summary>
    /// 标题栏内容模板, 对应 WindowXCaption.HeaderTemplate; 为空时显示 Title
    /// </summary>
    public IDataTemplate? CaptionHeaderTemplate
    {
        get => GetValue(CaptionHeaderTemplateProperty);
        set => SetValue(CaptionHeaderTemplateProperty, value);
    }

    /// <summary>
    /// 标题栏阴影色, 对应 WindowXCaption.ShadowColor
    /// </summary>
    public Color CaptionShadowColor
    {
        get => GetValue(CaptionShadowColorProperty);
        set => SetValue(CaptionShadowColorProperty, value);
    }

    /// <summary>
    /// 盖在内容上面的一层, 对应 WindowX.Overlayer
    /// </summary>
    public object? Overlayer
    {
        get => GetValue(OverlayerProperty);
        set => SetValue(OverlayerProperty, value);
    }

    /// <summary>
    /// 覆盖层是否显示, 对应 WindowX.IsOverlayerVisible
    /// </summary>
    public bool IsOverlayerVisible
    {
        get => GetValue(IsOverlayerVisibleProperty);
        set => SetValue(IsOverlayerVisibleProperty, value);
    }

    /// <summary>
    /// 遮罩是否显示, 对应 WindowX.IsMaskVisible (盖在内容上、覆盖层下的半透明一层)
    /// </summary>
    public bool IsMaskVisible
    {
        get => GetValue(IsMaskVisibleProperty);
        set => SetValue(IsMaskVisibleProperty, value);
    }

    /// <summary>
    /// 遮罩的颜色, 对应 WindowX.MaskBrush
    /// </summary>
    public IBrush? MaskBrush
    {
        get => GetValue(MaskBrushProperty);
        set => SetValue(MaskBrushProperty, value);
    }

    public object? ToastContent
    {
        get => GetValue(ToastContentProperty);
        set => SetValue(ToastContentProperty, value);
    }

    public bool IsToastVisible
    {
        get => GetValue(IsToastVisibleProperty);
        set => SetValue(IsToastVisibleProperty, value);
    }

    private bool? dialogResult;
    private int toastSequence;

    public bool? DialogResult
    {
        get => dialogResult;
        set
        {
            dialogResult = value;
            if (!IsClosed)
                Close();
        }
    }

    /// <summary>
    /// 关闭按钮的样式, 对应 WindowXCaption.CloseButtonStyle
    /// </summary>
    public ControlTheme? CaptionCloseButtonTheme
    {
        get => GetValue(CaptionCloseButtonThemeProperty);
        set => SetValue(CaptionCloseButtonThemeProperty, value);
    }

    /// <summary>
    /// 最小化按钮的样式, 对应 WindowXCaption.MinimizeButtonStyle
    /// </summary>
    public ControlTheme? CaptionMinimizeButtonTheme
    {
        get => GetValue(CaptionMinimizeButtonThemeProperty);
        set => SetValue(CaptionMinimizeButtonThemeProperty, value);
    }

    /// <summary>
    /// 最大化按钮的样式, 对应 WindowXCaption.MaximizeButtonStyle
    /// </summary>
    public ControlTheme? CaptionMaximizeButtonTheme
    {
        get => GetValue(CaptionMaximizeButtonThemeProperty);
        set => SetValue(CaptionMaximizeButtonThemeProperty, value);
    }

    /// <summary>
    /// 窗口是否已经关掉, 对应 WindowX.IsClosed
    /// </summary>
    public bool IsClosed { get; private set; }

    /// <summary>
    /// 按住这个元素可以拖动窗口, 对应 WindowX.IsDragMoveArea 附加属性
    /// </summary>
    public static readonly AttachedProperty<bool> IsDragMoveAreaProperty =
        AvaloniaProperty.RegisterAttached<VPetWindow, Control, bool>("IsDragMoveArea");

    public static bool GetIsDragMoveArea(Control control) => control.GetValue(IsDragMoveAreaProperty);
    public static void SetIsDragMoveArea(Control control, bool value) => control.SetValue(IsDragMoveAreaProperty, value);

    static VPetWindow()
    {
        IsDragMoveAreaProperty.Changed.AddClassHandler<Control>((control, e) =>
        {
            if (e.NewValue is true)
                control.PointerPressed += DragMoveArea_PointerPressed;
            else
                control.PointerPressed -= DragMoveArea_PointerPressed;
        });
    }

    private static void DragMoveArea_PointerPressed(object? sender, PointerPressedEventArgs e)
    {
        if (sender is Control control && e.GetCurrentPoint(control).Properties.IsLeftButtonPressed
            && TopLevel.GetTopLevel(control) is Window window)
            window.BeginMoveDrag(e);
    }

    /// <summary>
    /// 窗口左边缘的屏幕坐标 (逻辑像素), 对应 WPF 的 Window.Left
    /// </summary>
    public double Left
    {
        get => Position.X / RenderScaling;
        set => Position = new PixelPoint((int)Math.Round(value * RenderScaling), Position.Y);
    }

    /// <summary>
    /// 窗口上边缘的屏幕坐标 (逻辑像素), 对应 WPF 的 Window.Top
    /// </summary>
    public double Top
    {
        get => Position.Y / RenderScaling;
        set => Position = new PixelPoint(Position.X, (int)Math.Round(value * RenderScaling));
    }

    public VPetWindow() : this(PlatformManager.CreateWindow())
    {
    }

    public VPetWindow(IWindowImpl impl) : base(impl)
    {
        WindowDecorations = WindowDecorations.None;
        WindowStartupLocation = WindowStartupLocation.CenterOwner;
        Closed += (_, _) => IsClosed = true;
    }

    protected override Type StyleKeyOverride => typeof(VPetWindow);

    protected override void OnApplyTemplate(TemplateAppliedEventArgs e)
    {
        base.OnApplyTemplate(e);
        //拉边框改大小: 自己画标题栏之后系统不再给, 模板里八条透明边接到 BeginResizeDrag
        foreach (var (name, edge) in new[]
        {
            ("PART_ResizeLeft", WindowEdge.West), ("PART_ResizeRight", WindowEdge.East),
            ("PART_ResizeTop", WindowEdge.North), ("PART_ResizeBottom", WindowEdge.South),
            ("PART_ResizeTopLeft", WindowEdge.NorthWest), ("PART_ResizeTopRight", WindowEdge.NorthEast),
            ("PART_ResizeBottomLeft", WindowEdge.SouthWest), ("PART_ResizeBottomRight", WindowEdge.SouthEast),
        })
        {
            if (e.NameScope.Find<Control>(name) is { } grip)
                grip.PointerPressed += (_, args) =>
                {
                    if (CanResize && WindowState == WindowState.Normal && args.GetCurrentPoint(grip).Properties.IsLeftButtonPressed)
                        BeginResizeDrag(edge, args);
                };
        }
        //标题栏: 按住拖动, 三个按钮
        if (e.NameScope.Find<Control>("PART_Caption") is { } caption)
            caption.PointerPressed += (s, args) =>
            {
                if (args.GetCurrentPoint(caption).Properties.IsLeftButtonPressed && !(args.Source is Button))
                    BeginMoveDrag(args);
            };
        if (e.NameScope.Find<Button>("PART_MinimizeButton") is { } minimize)
        {
            minimize.Click += (_, _) => WindowState = WindowState.Minimized;
            if (CaptionMinimizeButtonTheme != null)
                minimize.Theme = CaptionMinimizeButtonTheme;
        }
        if (e.NameScope.Find<Button>("PART_MaximizeButton") is { } maximize)
        {
            maximize.Click += (_, _) => WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized;
            if (CaptionMaximizeButtonTheme != null)
                maximize.Theme = CaptionMaximizeButtonTheme;
        }
        if (e.NameScope.Find<Button>("PART_CloseButton") is { } close)
        {
            close.Click += (_, _) => Close();
            if (CaptionCloseButtonTheme != null)
                close.Theme = CaptionCloseButtonTheme;
        }
    }

    /// <summary>
    /// 模态显示并等到关闭, 对应 WPF 的 Window.ShowDialog()
    /// </summary>
    /// Avalonia 的 ShowDialog 是异步的; Windows 版的代码都是同步写法 (弹完接着往下走),
    /// 这里用 DispatcherFrame 把消息循环推进去等, 调用方的代码才能原样保留.
    public bool? ShowDialog() => ShowDialog(null);

    /// <summary>
    /// 模态显示并等到关闭, 指定属主
    /// </summary>
    public new bool? ShowDialog(Window? owner)
    {
        dialogResult = null;
        owner ??= Owner as Window ?? DialogService.DefaultOwner;
        var frame = new DispatcherFrame();
        Closed += (_, _) => frame.Continue = false;
        if (owner != null && owner.IsVisible)
            _ = base.ShowDialog(owner);
        else
            Show();
        Dispatcher.UIThread.PushFrame(frame);
        return DialogResult;
    }

    /// <summary>
    /// 在窗口底部飘一条提示, 对应 WindowX.Toast
    /// </summary>
    public void Toast(string message, int duration = 3000, MessageBoxIcon icon = MessageBoxIcon.None)
    {
        Dispatcher.UIThread.Post(async () =>
        {
            int seq = ++toastSequence;
            var grid = new Grid { ColumnDefinitions = new ColumnDefinitions("Auto,*") };
            var (glyph, iconBrush) = icon switch
            {
                MessageBoxIcon.Success => ("\uEB80", (IBrush)new SolidColorBrush(Color.FromRgb(0x52, 0xA8, 0x32))),
                MessageBoxIcon.Info => ("\uEE58", this.FindResource("DARKPrimary") as IBrush ?? Brushes.DodgerBlue),
                MessageBoxIcon.Warning => ("\uECA0", (IBrush)new SolidColorBrush(Color.FromRgb(0xE6, 0xA2, 0x00))),
                MessageBoxIcon.Error => ("\uEB96", this.FindResource("DangerBrush") as IBrush ?? Brushes.Red),
                MessageBoxIcon.Question => ("\uF044", this.FindResource("DARKPrimary") as IBrush ?? Brushes.DodgerBlue),
                _ => (null, null)
            };
            if (glyph != null)
            {
                var iconBlock = new TextBlock
                {
                    Text = glyph,
                    FontFamily = this.FindResource("RemixIcon") as FontFamily ?? FontFamily.Default,
                    FontSize = 18,
                    FontWeight = FontWeight.Normal,
                    Foreground = iconBrush,
                    Margin = new Thickness(0, 0, 8, 0),
                    VerticalAlignment = VerticalAlignment.Center,
                };
                Grid.SetColumn(iconBlock, 0);
                grid.Children.Add(iconBlock);
            }
            var textBlock = new TextBlock
            {
                Text = message,
                FontSize = 14,
                FontWeight = FontWeight.SemiBold,
                TextWrapping = TextWrapping.Wrap,
                Foreground = this.FindResource("PrimaryText") as IBrush ?? Brushes.Black,
                VerticalAlignment = VerticalAlignment.Center,
            };
            Grid.SetColumn(textBlock, 1);
            grid.Children.Add(textBlock);

            var label = new Border
            {
                Background = this.FindResource("PrimaryTrans") as IBrush,
                BorderBrush = this.FindResource("DARKPrimary") as IBrush,
                BorderThickness = new Thickness(1.5),
                CornerRadius = new CornerRadius(10),
                Padding = new Thickness(16, 10),
                MaxWidth = 420,
                HorizontalAlignment = HorizontalAlignment.Center,
                VerticalAlignment = VerticalAlignment.Bottom,
                Margin = new Thickness(0, 0, 0, 44),
                IsHitTestVisible = false,
                BoxShadow = BoxShadows.Parse("0 4 18 0 #A6000000"),
                Child = grid,
            };
            ToastContent = label;
            IsToastVisible = true;
            await System.Threading.Tasks.Task.Delay(duration);
            if (seq == toastSequence && ReferenceEquals(ToastContent, label))
            {
                ToastContent = null;
                IsToastVisible = false;
            }
        });
    }

    /// <summary>
    /// 激活并置前, 对应 WPF 的 Window.Focus()
    /// </summary>
    public new bool Focus()
    {
        Activate();
        return base.Focus();
    }
}
