using System;
using System.ComponentModel;
using System.IO;
using System.Runtime.InteropServices;

namespace DSPAAMod.Interop
{
    // Shared by the ordinary plugin and the early preloader; no Unity dependency.
    internal static class NativeModule
    {
        [DllImport("kernel32.dll", EntryPoint = "LoadLibraryExW", CharSet = CharSet.Unicode, ExactSpelling = true, SetLastError = true)]
        private static extern IntPtr LoadLibraryEx(string path, IntPtr file, uint flags);

        internal static IntPtr Load(string path)
        {
            path = Path.GetFullPath(path);
            // Search the explicit module directory and Windows' safe default directories.
            // Never fall back to a different copy of this module in the working directory.
            IntPtr module = LoadLibraryEx(path, IntPtr.Zero, 0x00000100 | 0x00001000);
            if (module == IntPtr.Zero)
            {
                int error = Marshal.GetLastWin32Error();
                throw new NativeModuleLoadException(error, path);
            }
            return module;
        }
    }

    internal sealed class NativeModuleLoadException : Win32Exception
    {
        internal string ModulePath { get; }
        internal NativeModuleLoadException(int error, string path)
            : base(error, "Cannot load DSPAANative.dll (Windows error " + error + ": " +
                new Win32Exception(error).Message + "). See BepInEx/LogOutput.log.")
        {
            ModulePath = path;
        }

        public override string ToString() => base.ToString() + Environment.NewLine +
            "Expected native module: " + ModulePath;
    }
}
