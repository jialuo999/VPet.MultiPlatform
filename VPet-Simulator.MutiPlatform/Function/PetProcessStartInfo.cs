using System;
using System.Diagnostics;
using System.IO;

namespace VPet_Simulator.MutiPlatform;

internal static class PetProcessStartInfo
{
    public static ProcessStartInfo Create(string processPath, string assemblyPath, bool useNativeWayland, string prefix)
    {
        var info = new ProcessStartInfo
        {
            FileName = processPath,
            UseShellExecute = true,
        };
        if (string.Equals(Path.GetFileNameWithoutExtension(processPath), "dotnet", StringComparison.OrdinalIgnoreCase))
            info.ArgumentList.Add(assemblyPath);
        if (useNativeWayland)
            info.ArgumentList.Add("wayland");

        // 默认存档也显式传空前缀，覆盖可能指向另一只宠物的 startup_ 标记。
        info.ArgumentList.Add("--prefix");
        info.ArgumentList.Add(prefix);
        return info;
    }
}
