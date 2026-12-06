#include "bootstrap-api.h"
#include <windows.h>
#include <shellapi.h>
#include <array>
#include <filesystem>
#include <fstream>
#include <stdexcept>
#include <string>

namespace {
namespace fs = std::filesystem;
struct Arguments {
    LPWSTR* values = nullptr;
    int count = 0;
    Arguments() { values = CommandLineToArgvW(GetCommandLineW(), &count); }
    ~Arguments() { if (values) LocalFree(values); }
};
std::string line(std::ifstream& input) {
    std::string value;
    if (!std::getline(input, value)) throw std::runtime_error("Incomplete presentation opt-in");
    if (!value.empty() && value.back() == '\r') value.pop_back();
    return value;
}
void failure(const fs::path& directory, const char* message) noexcept {
    try {
        fs::create_directories(directory);
        std::ofstream log(directory / "bootstrap-loader.log", std::ios::app);
        log << "Presentation bootstrap inactive: " << message << '\n';
    } catch (...) {}
}
} // namespace

// Unity owns discovery through its explicit boot.config PreInit setting. No XR
// provider/flags are registered, and DllMain performs no initialization or teardown.
extern "C" __declspec(dllexport) void __stdcall XRSDKPreInit(void*) noexcept {
    fs::path diagnostics;
    try {
        std::array<wchar_t, 32768> image{};
        const auto length = GetModuleFileNameW(nullptr, image.data(), static_cast<DWORD>(image.size()));
        if (!length || length >= image.size() || _wcsicmp(fs::path(image.data()).filename().c_str(), L"DSPGAME.exe"))
            return;
        Arguments arguments;
        if (!arguments.values) return;
        bool enabled = false, seenEnable = false;
        fs::path preloader;
        for (int i = 1; i < arguments.count; ++i) {
            const std::wstring key = arguments.values[i];
            if (key == L"--doorstop-enable") {
                if (seenEnable || i + 1 >= arguments.count) return;
                seenEnable = true;
                enabled = _wcsicmp(arguments.values[++i], L"true") == 0;
            } else if (key == L"--doorstop-target" || key == L"--doorstop-target-assembly") {
                if (!preloader.empty() || i + 1 >= arguments.count) return;
                preloader = arguments.values[++i];
            }
        }
        // Vanilla launches and other profiles are deliberately untouched.
        if (!enabled || !preloader.is_absolute() ||
            _wcsicmp(preloader.filename().c_str(), L"BepInEx.Preloader.dll") ||
            _wcsicmp(preloader.parent_path().filename().c_str(), L"core"))
            return;
        const auto profile = fs::weakly_canonical(preloader).parent_path().parent_path();
        const auto optin = profile / "config/dspaa.present.optin";
        if (!fs::is_regular_file(optin)) return;
        diagnostics = profile / "cache/DSPAAMod";
        std::ifstream manifest(optin);
        if (line(manifest) != "DSPAASR-PRESENT-1") throw std::runtime_error("Unknown presentation opt-in ABI");
        const auto modeLine = line(manifest);
        if (modeLine != "mode=trace" && modeLine != "mode=present") throw std::runtime_error("Unsupported presentation bootstrap mode");
        const uint32_t mode = modeLine == "mode=present" ? 1 : 0;
        fs::path plugin;
        for (const auto* relative : {L"plugins/DSPAASR", L"plugins/NordLandeW-DSPAASR"}) {
            const auto candidate = profile / relative;
            if (!fs::is_regular_file(candidate / "DSPAAMod.dll")) continue;
            if (!plugin.empty()) throw std::runtime_error("Multiple enabled DSPAASR installations");
            plugin = candidate;
        }
        if (plugin.empty()) throw std::runtime_error("DSPAASR is disabled or absent from this profile");
        const auto module = LoadLibraryExW((plugin / "DSPAANative.dll").c_str(), nullptr,
                                           LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
        if (!module)
            throw std::runtime_error("Cannot load the native plugin");
        // Entry/callback addresses may remain in Unity or API trampolines. Never
        // unload a possibly active presentation module, even after an error.
        HMODULE pinned = nullptr;
        if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN, (plugin / "DSPAANative.dll").c_str(), &pinned))
            throw std::runtime_error("Cannot pin the presentation module");
        const auto entry = reinterpret_cast<DspAaPresentationBootstrap>(GetProcAddress(module, "DspAaBootstrapPresentation"));
        if (!entry || entry(dspaaPresentationBootstrapAbi, plugin.c_str(), diagnostics.c_str(), mode) != 1)
            throw std::runtime_error("Native presentation bootstrap rejected initialization");
    } catch (const std::exception& error) {
        if (!diagnostics.empty()) failure(diagnostics, error.what());
    } catch (...) {
        if (!diagnostics.empty()) failure(diagnostics, "Unknown early-entry failure");
    }
}
