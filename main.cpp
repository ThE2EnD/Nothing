// NightmareProject - multi-game launcher + external ESP + trainer + Lua executor
// Currently supported profiles: GTA V (story mode / offline) and Demo mode.
// Build: Release | x64, C++17, Console subsystem.
//  - Do NOT define WIN32_LEAN_AND_MEAN.
//  - Lua 5.4 sources compiled as C (all src/*.c except lua.c / luac.c), folder with lua.hpp in include dirs.
//  - Run as administrator for live mode.
//  - "NightmareProject.exe --demo" / "--gta5" skip the game selection window.
#define NOMINMAX
#include <windows.h>
#include <objidl.h>
#include <mmsystem.h>
#include <tlhelp32.h>
#include <algorithm>
using std::min;
using std::max;
#include <gdiplus.h>
#include <lua.hpp>
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <cmath>
#include <string>
#include <vector>
#include <deque>
#include <mutex>
#include <thread>
#include <sstream>
#include <fstream>
#include <iostream>
#include <filesystem>
#include <type_traits>
#pragma comment(lib, "gdiplus.lib")
#pragma comment(lib, "winmm.lib")
#pragma comment(lib, "version.lib")
using namespace Gdiplus;
namespace fs = std::filesystem;
// ============================================================================
// OFFSETS (GTA V build 3258 dump)
// ============================================================================
namespace off {
    // Engine (module base + value)
    inline constexpr uintptr_t World = 0x25B14B0;
    inline constexpr uintptr_t Viewport = 0x201DBA0;
    inline constexpr uintptr_t Camera = 0x201E7D0;
    inline constexpr uintptr_t CamGameplayDirector = 0x201ED50;
    inline constexpr uintptr_t ReplayInterface = 0x1FBD4F0;
    inline constexpr uintptr_t PedPool = 0x25B1758;
    inline constexpr uintptr_t VehiclePool = 0x2F23F78;
    inline constexpr uintptr_t NetworkPlayerMgr = 0x2244218;
    inline constexpr uintptr_t NetworkObjectMgr = 0x2982050;
    inline constexpr uintptr_t BlipList = 0x2023400;
    inline constexpr uintptr_t Swapchain = 0x2D2CAA0;
    inline constexpr uintptr_t AimCPed = 0x1F73508;
    inline constexpr uintptr_t PlayerNames = 0x1E63C68;
    inline constexpr uintptr_t SkySettings = 0x2721250;
    inline constexpr uintptr_t GameBuildString = 0x22295B0;
    inline constexpr uintptr_t RaycastXWord = 0x2CFA4E0;
    inline constexpr uintptr_t StreamableTextureDict = 0x26671F0;
    inline constexpr uintptr_t IsSessionStarted = 0x1F74BD8;   // scalar
    inline constexpr uintptr_t LocalPlayer = 0x8;      // *(World + 0x8) -> CPed*
    inline constexpr uintptr_t ViewMatrix = 0x250;     // *(Viewport) + 0x250
    // CPed
    inline constexpr uintptr_t PlayerInfo = 0x10A8;
    inline constexpr uintptr_t WeaponManager = 0x10B8;
    inline constexpr uintptr_t Health = 0x280;
    inline constexpr uintptr_t MaxHealth = 0x284;      // heuristic
    inline constexpr uintptr_t Armor = 0x150C;
    inline constexpr uintptr_t GodFlag = 0x189;
    inline constexpr uintptr_t Velocity = 0x320;
    inline constexpr uintptr_t ConfigFlags = 0x1444;
    inline constexpr uintptr_t LastVehicle = 0xDD0;
    inline constexpr uintptr_t ModelInfo = 0x20;
    inline constexpr uintptr_t Navigation = 0x30;
    inline constexpr uintptr_t NetObject = 0x2C8;
    inline constexpr uintptr_t Intelligence = 0x810;
    inline constexpr uintptr_t EntityType = 0x2B;
    // Skeleton / fragInst (heuristic, re-verify on other builds)
    inline constexpr uintptr_t BoneMatrix = 0xFF8;     // ped + this -> frag/skeleton pointer
    inline constexpr uintptr_t SkelO1 = 0x78;          // frag + this
    inline constexpr uintptr_t SkelO2 = 0x0;
    inline constexpr uintptr_t SkelStride = 0x40;      // one 4x4 matrix per bone
    inline constexpr uintptr_t SkelTrans = 0xC;        // translation = m[3], m[7], m[11]
    // CPlayerInfo
    inline constexpr uintptr_t PlayerName = 0x100;
    inline constexpr uintptr_t PlayerNetId = 0x88;
    inline constexpr uintptr_t Stamina = 0x16E4;       // heuristic
    // CEntity / CNav
    inline constexpr uintptr_t EntityMatrix = 0x60;
    inline constexpr uintptr_t PosFallback = 0x90;
    inline constexpr uintptr_t NavPos = 0x50;          // *(ped + 0x30) + 0x50
    // CVehicle
    inline constexpr uintptr_t VehDriver = 0xC98;
    inline constexpr uintptr_t VehHandling = 0x960;
    inline constexpr uintptr_t VehHealth = 0x280;      // entity health (heuristic)
    inline constexpr uintptr_t EngineHealth = 0xA48;
    inline constexpr uintptr_t EngineState = 0x21C;
    inline constexpr uintptr_t VehSpeed = 0xD50;
    inline constexpr uintptr_t Seatbelt = 0x143C;
    inline constexpr uintptr_t PetrolTank = 0x130;
    inline constexpr uintptr_t BodyHealth = 0x840;
    inline constexpr uintptr_t DoorLock = 0x13C0;
    // CWeapon
    inline constexpr uintptr_t WpnRecoil = 0x2E8;
    inline constexpr uintptr_t WpnSpread = 0x178;
    inline constexpr uintptr_t WpnDamage = 0xB0;
    inline constexpr uintptr_t WpnAmmoType = 0x41C;
    inline constexpr uintptr_t WpnNameHash = 0x250;
    // ReplayInterface
    inline constexpr uintptr_t PedInterface = 0x18;
    inline constexpr uintptr_t VehicleInterface = 0xD10;
    // CPedInterface layout (UNVERIFIED - check with the debug line / ReClass)
    inline constexpr uintptr_t PedList = 0x100;
    inline constexpr uintptr_t PedMax = 0x108;
    inline constexpr uintptr_t PedStride = 0x10;       // {CPed*, handle}
}
// ============================================================================
// GAME PROFILES (what the launcher lists)
//   To support another game: add a row here and give it its own offset set.
// ============================================================================
struct GameProfile {
    const wchar_t* name;        // shown in the launcher
    const wchar_t* shortName;   // shown inside the overlay menu
    const wchar_t* subtitle;    // launcher description
    const wchar_t* icon;        // 1-2 letters drawn in the card icon
    const wchar_t* exe;         // process name
    const wchar_t* module;      // main module name
    const wchar_t* wndClass;    // game window class (for overlay placement)
    int build;                  // expected build (0 = n/a)
    bool demo;                  // true = no process, simulated data
};
static const GameProfile kGames[] = {
    { L"Grand Theft Auto V", L"GTA V STORY MODE", L"Story mode / offline  -  build 3258 offsets",
      L"V", L"GTA5.exe", L"GTA5.exe", L"grcWindow", 3258, false },
    { L"Demo Mode", L"DEMO", L"No game needed - simulated NPCs to test the overlay and Lua",
      L"D", L"", L"", L"", 0, true },
};
static const int kGameCount = (int)(sizeof(kGames) / sizeof(kGames[0]));
static const GameProfile* g_game = &kGames[0];
static bool g_changeGame = false;      // Settings -> "Change game"
// ============================================================================
// TYPES / STATE
// ============================================================================
struct Vec2 { float x = 0.f, y = 0.f; };
struct Vec3 { float x = 0.f, y = 0.f, z = 0.f; };
enum Bone {
    B_HEAD, B_NECK, B_CHEST, B_PELVIS,
    B_LSHO, B_LELB, B_LHAND, B_RSHO, B_RELB, B_RHAND,
    B_LHIP, B_LKNEE, B_LFOOT, B_RHIP, B_RKNEE, B_RFOOT,
    B_COUNT
};
struct PedSnapshot {
    Vec3 pos;
    float hp = 0.f, maxHp = 200.f, armor = 0.f, dist = 0.f;
    Vec3 fwd{ 0.f, 1.f, 0.f }, right{ 1.f, 0.f, 0.f };   // horizontal heading
    Vec3 bones[B_COUNT];
    bool realBones = false;                               // false = estimated skeleton
    float phase = 0.f;
};
struct StatusInfo {
    float hp = 0.f, maxHp = 200.f, armor = 0.f, vehHp = 0.f, vehEngHp = 0.f;
    bool inVehicle = false;
    int pedCount = 0, skelReal = 0, skelEst = 0;
};
struct Config {
    bool esp = true, boxes = true, bars = true, dist = true, snaplines = false;
    bool crosshair = true, watermark = true, altMatrix = false;
    bool skeleton = true, cornerBox = true, boxFill = true, headDot = true;
    bool hpText = false, distFade = true, skelEstimate = false;
    int thickness = 1, maxDist = 250;
    bool aimbot = false, aimFovDraw = true;
    float aimFov = 150.f, aimSmooth = 5.f, aimHeight = 0.70f;
    int aimKey = VK_RBUTTON;
    bool godmode = false, stamina = false, vehRepair = false;
};
static bool g_running = true;
static bool g_forceDemo = false;
static bool g_demoMode = true;
static HANDLE g_hProcess = nullptr;
static uintptr_t g_base = 0;
static DWORD g_pid = 0;
static int g_build = 0;
static Config g_cfg;
static StatusInfo g_status;
static std::vector<PedSnapshot> g_peds;
static uintptr_t g_localPed = 0;
static Vec3 g_myPos;
static float g_viewMatrix[16] = { 0 };
static bool g_matrixOk = false;
static int g_sw = 1920, g_sh = 1080;     // size of the area we draw on
static int g_ox = 0, g_oy = 0;           // overlay origin on screen
static const Color PALETTE[] = {
    Color(255, 168, 85, 247), Color(255, 59, 130, 246), Color(255, 34, 197, 94),
    Color(255, 239, 68, 68),  Color(255, 249, 115, 22), Color(255, 6, 182, 212)
};
static int g_themeIdx = 0;
static Color ThemeColor(BYTE a = 255) {
    Color c = PALETTE[g_themeIdx % 6];
    return Color(a, c.GetR(), c.GetG(), c.GetB());
}
static HWND g_overlayWnd = nullptr, g_gameWnd = nullptr;
static bool g_gameFocused = true;        // hotkeys / key.down allowed
static bool g_menuOpen = true;
static int g_tab = 0;
static int g_menuX = 120, g_menuY = 80;
static POINT g_dragOff = { 0, 0 };
static bool g_dragging = false;
static int g_scriptScroll = 0;
static int g_wheel = 0;
// per-frame input
static bool g_mDown = false, g_mDownPrev = false, g_mClick = false;
static POINT g_mouse = { 0, 0 };
struct KeyState { bool up = false, down = false, left = false, right = false, enter = false; };
static KeyState g_k;
static bool KeyPressed(int vk) {
    static bool prev[256] = { false };
    bool d = (GetAsyncKeyState(vk) & 0x8000) != 0;
    bool r = d && !prev[vk & 255];
    prev[vk & 255] = d;
    return r;
}
static void PollMouse() {
    g_mDownPrev = g_mDown;
    g_mDown = (GetAsyncKeyState(VK_LBUTTON) & 0x8000) != 0;
    g_mClick = g_mDown && !g_mDownPrev;
    POINT p; GetCursorPos(&p);
    g_mouse.x = p.x - g_ox;
    g_mouse.y = p.y - g_oy;
}
// ============================================================================
// STRING HELPERS
// ============================================================================
static std::wstring Widen(const std::string& s) {
    if (s.empty()) return L"";
    int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), nullptr, 0);
    if (n <= 0) return L"";
    std::wstring w((size_t)n, L'\0');
    MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), &w[0], n);
    return w;
}
static std::string Narrow(const wchar_t* w) {
    if (!w || !*w) return "";
    int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr);
    if (n <= 1) return "";
    std::string s((size_t)n, '\0');
    WideCharToMultiByte(CP_UTF8, 0, w, -1, &s[0], n, nullptr, nullptr);
    s.resize((size_t)n - 1);
    return s;
}
static std::string GetClipboardUtf8() {
    std::string out;
    if (!OpenClipboard(nullptr)) return out;
    HANDLE h = GetClipboardData(CF_UNICODETEXT);
    if (h) {
        const wchar_t* w = (const wchar_t*)GlobalLock(h);
        if (w) { out = Narrow(w); GlobalUnlock(h); }
    }
    CloseClipboard();
    return out;
}
static std::string ReadFileAll(const fs::path& p) {
    std::ifstream f(p, std::ios::binary);
    if (!f) return "";
    std::stringstream ss; ss << f.rdbuf();
    std::string s = ss.str();
    if (s.size() >= 3 && (unsigned char)s[0] == 0xEF && (unsigned char)s[1] == 0xBB && (unsigned char)s[2] == 0xBF)
        s.erase(0, 3);
    return s;
}
static int ClampI(long long v, int lo, int hi) { return (int)(v < lo ? lo : (v > hi ? hi : v)); }
static float ClampF(float v, float lo, float hi) { return v < lo ? lo : (v > hi ? hi : v); }
// ============================================================================
// MEMORY
// ============================================================================
static bool IsValidPtr(uintptr_t p) { return p >= 0x10000 && p < 0x7FFFFFFEFFFFULL; }
template <typename T>
static bool TryRead(uintptr_t addr, T& out) {
    if (!g_hProcess || !IsValidPtr(addr)) return false;
    SIZE_T rd = 0;
    return ReadProcessMemory(g_hProcess, (LPCVOID)addr, &out, sizeof(T), &rd) && rd == sizeof(T);
}
template <typename T>
static T ReadMem(uintptr_t addr, T def = T()) {
    T v{};
    return TryRead(addr, v) ? v : def;
}
template <typename T>
static bool WriteMem(uintptr_t addr, const T& v) {
    if (!g_hProcess || !IsValidPtr(addr)) return false;
    SIZE_T wr = 0;
    return WriteProcessMemory(g_hProcess, (LPVOID)addr, &v, sizeof(T), &wr) && wr == sizeof(T);
}
static bool ReadBuffer(uintptr_t addr, void* buf, size_t sz) {
    if (!g_hProcess || !IsValidPtr(addr) || !buf || !sz) return false;
    SIZE_T rd = 0;
    return ReadProcessMemory(g_hProcess, (LPCVOID)addr, buf, sz, &rd) && rd == sz;
}
// ============================================================================
// PROCESS
// ============================================================================
static DWORD FindProcId(const wchar_t* name) {
    DWORD pid = 0;
    if (!name || !name[0]) return 0;
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return 0;
    PROCESSENTRY32W pe{}; pe.dwSize = sizeof(pe);
    if (Process32FirstW(snap, &pe)) {
        do {
            if (_wcsicmp(pe.szExeFile, name) == 0) { pid = pe.th32ProcessID; break; }
        } while (Process32NextW(snap, &pe));
    }
    CloseHandle(snap);
    return pid;
}
static uintptr_t GetModuleBase(DWORD pid, const wchar_t* mod, wchar_t* pathOut = nullptr, size_t pathCap = 0) {
    uintptr_t base = 0;
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPMODULE | TH32CS_SNAPMODULE32, pid);
    if (snap == INVALID_HANDLE_VALUE) return 0;
    MODULEENTRY32W me{}; me.dwSize = sizeof(me);
    if (Module32FirstW(snap, &me)) {
        do {
            if (_wcsicmp(me.szModule, mod) == 0) {
                base = (uintptr_t)me.modBaseAddr;
                if (pathOut && pathCap) wcsncpy_s(pathOut, pathCap, me.szExePath, _TRUNCATE);
                break;
            }
        } while (Module32NextW(snap, &me));
    }
    CloseHandle(snap);
    return base;
}
static bool IsBattlEyeRunning() {
    return FindProcId(L"BEService.exe") != 0 || FindProcId(L"GTA5_BE.exe") != 0;
}
static int DetectBuild(const wchar_t* path) {
    if (!path || !path[0]) return 0;
    DWORD h = 0, sz = GetFileVersionInfoSizeW(path, &h);
    if (!sz) return 0;
    std::vector<BYTE> data(sz);
    if (!GetFileVersionInfoW(path, 0, sz, data.data())) return 0;
    VS_FIXEDFILEINFO* fi = nullptr; UINT len = 0;
    if (!VerQueryValueW(data.data(), L"\\", (LPVOID*)&fi, &len) || !fi) return 0;
    return (int)HIWORD(fi->dwFileVersionLS);
}
static void LogLua(const std::string& m);
static void DetachGame(const char* why) {
    if (g_hProcess) CloseHandle(g_hProcess);
    g_hProcess = nullptr; g_base = 0; g_pid = 0; g_build = 0;
    g_demoMode = true; g_localPed = 0; g_matrixOk = false;
    g_peds.clear();
    g_gameWnd = nullptr;
    std::printf("[i] %s -> DEMO mode\n", why);
}
static bool TryAttach() {
    if (!g_game || g_game->demo) return false;
    if (IsBattlEyeRunning()) return false;      // story mode only: never touch a BattlEye-protected game
    DWORD pid = FindProcId(g_game->exe);
    if (!pid) return false;
    HANDLE h = OpenProcess(PROCESS_VM_READ | PROCESS_VM_WRITE | PROCESS_VM_OPERATION |
        PROCESS_QUERY_LIMITED_INFORMATION | SYNCHRONIZE, FALSE, pid);
    if (!h) { std::printf("[!] OpenProcess failed (%lu). Run as administrator.\n", GetLastError()); return false; }
    wchar_t path[MAX_PATH] = { 0 };
    uintptr_t base = GetModuleBase(pid, g_game->module, path, MAX_PATH);
    if (!base) { CloseHandle(h); return false; }
    g_hProcess = h; g_base = base; g_pid = pid;
    g_build = DetectBuild(path);
    g_demoMode = false;
    g_gameWnd = FindWindowW(g_game->wndClass, nullptr);
    std::printf("[+] Attached %ls pid=%lu base=0x%llx build=%d\n", g_game->exe, pid, (unsigned long long)base, g_build);
    if (g_game->build && g_build != g_game->build)
        std::printf("[!] Build %d != expected %d: offsets may be wrong (running anyway).\n", g_build, g_game->build);
    return true;
}
// ============================================================================
// WORLD TO SCREEN
// ============================================================================
static bool WorldToScreen(const Vec3& w, Vec2& s) {
    if (!g_matrixOk) return false;
    const float* m = g_viewMatrix;
    bool alt = g_cfg.altMatrix && !g_demoMode;
    float cx, cy, cw;
    if (!alt) {
        cx = w.x * m[0] + w.y * m[4] + w.z * m[8] + m[12];
        cy = w.x * m[1] + w.y * m[5] + w.z * m[9] + m[13];
        cw = w.x * m[3] + w.y * m[7] + w.z * m[11] + m[15];
    }
    else {
        cx = w.x * m[0] + w.y * m[1] + w.z * m[2] + m[3];
        cy = w.x * m[4] + w.y * m[5] + w.z * m[6] + m[7];
        cw = w.x * m[12] + w.y * m[13] + w.z * m[14] + m[15];
    }
    if (cw < 0.001f) return false;
    s.x = (g_sw * 0.5f) * (1.f + cx / cw);
    s.y = (g_sh * 0.5f) * (1.f - cy / cw);
    return true;
}
// ============================================================================
// AIM ASSIST (story mode only: relative mouse movement toward nearest NPC)
// ============================================================================
static void MoveMouseRelative(int dx, int dy) {
    INPUT in{};
    in.type = INPUT_MOUSE;
    in.mi.dx = dx;
    in.mi.dy = dy;
    in.mi.dwFlags = MOUSEEVENTF_MOVE;
    SendInput(1, &in, sizeof(INPUT));
}
static void UpdateAimAssist() {
    if (!g_cfg.aimbot || g_menuOpen || g_demoMode || !g_matrixOk || !g_gameFocused) return;
    if (!(GetAsyncKeyState(g_cfg.aimKey) & 0x8000)) return;
    const float cx = g_sw * 0.5f, cy = g_sh * 0.5f;
    float best = g_cfg.aimFov;
    Vec2 target;
    bool found = false;
    for (const auto& p : g_peds) {
        if (p.hp <= 100.f || p.hp > 2000.f) continue;
        if (p.dist > (float)g_cfg.maxDist) continue;
        Vec3 a = p.pos; a.z += g_cfg.aimHeight;
        Vec2 sp;
        if (!WorldToScreen(a, sp)) continue;
        float d = std::sqrt((sp.x - cx) * (sp.x - cx) + (sp.y - cy) * (sp.y - cy));
        if (d < best) { best = d; target = sp; found = true; }
    }
    if (!found) return;
    float smooth = (std::max)(1.f, g_cfg.aimSmooth);
    int dx = (int)std::lround((target.x - cx) / smooth);
    int dy = (int)std::lround((target.y - cy) / smooth);
    if (dx == 0 && std::fabs(target.x - cx) > 1.2f) dx = target.x > cx ? 1 : -1;
    if (dy == 0 && std::fabs(target.y - cy) > 1.2f) dy = target.y > cy ? 1 : -1;
    MoveMouseRelative(dx, dy);
}
// ============================================================================
// SKELETON
//   Chain (from the offset dump): ped + BoneMatrix -> + SkelO1 -> matrices, stride SkelStride,
//   translation at m[3]/m[7]/m[11].  The dump does not say how many pointer hops there are or
//   whether the matrices are world or entity-local, so every combination is tried and the first
//   one that yields a human-sized skeleton is cached (see ReadPedBones).
// ============================================================================
static const int kBoneLinks[][2] = {
    { B_HEAD, B_NECK },{ B_NECK, B_CHEST },{ B_CHEST, B_PELVIS },
    { B_NECK, B_LSHO },{ B_LSHO, B_LELB },{ B_LELB, B_LHAND },
    { B_NECK, B_RSHO },{ B_RSHO, B_RELB },{ B_RELB, B_RHAND },
    { B_PELVIS, B_LHIP },{ B_LHIP, B_LKNEE },{ B_LKNEE, B_LFOOT },
    { B_PELVIS, B_RHIP },{ B_RHIP, B_RKNEE },{ B_RKNEE, B_RFOOT },
};
// Matrix index of each bone. PLACEHOLDER values: the dump has no bone-tag table.
// Use game.bone_dump() in the console to find the right slots, then game.bone_slot(bone, slot).
// Until they are right, ValidSkeleton() rejects the result and the estimated skeleton is drawn.
static int g_boneSlot[B_COUNT] = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 };
static uintptr_t g_fragOff = off::BoneMatrix;
static uintptr_t g_skelO1 = off::SkelO1;
static uintptr_t g_skelO2 = off::SkelO2;
static uintptr_t g_skelStride = off::SkelStride;
static uintptr_t g_skelTrans = off::SkelTrans;
static int g_boneForce = -1;          // -1 = auto-detect, otherwise combo 0..11
static int g_boneFound = -1;          // detected combo, -1 = none yet
static int g_boneFailStreak = 0;
static ULONGLONG g_boneLastSearch = 0;
// combo = chain * 4 + layout * 2 + space
//   chain : 0 = *(*(ped+frag)+o1)+o2   1 = (*(ped+frag))+o1+o2   2 = *(*(*(ped+frag)+o1)+o2)
//   layout: 0 = translation at m[3],m[7],m[11]   1 = translation at m[12],m[13],m[14]
//   space : 0 = world positions                  1 = entity-local (transformed by entity matrix)
// Local offsets {right, forward, up} from the ped origin (origin is roughly pelvis height, ground at -1.0)
static const float kEstimate[B_COUNT][3] = {
    { 0.00f, 0.03f,  0.72f },{ 0.00f, 0.02f,  0.56f },{ 0.00f, 0.00f,  0.38f },{ 0.00f, 0.00f, -0.02f },
    { -0.21f, 0.00f,  0.48f },{ -0.28f, 0.03f,  0.22f },{ -0.30f, 0.09f, -0.02f },
    { 0.21f, 0.00f,  0.48f },{ 0.28f, 0.03f,  0.22f },{ 0.30f, 0.09f, -0.02f },
    { -0.10f, 0.00f, -0.05f },{ -0.11f, 0.03f, -0.52f },{ -0.12f, 0.00f, -0.96f },
    { 0.10f, 0.00f, -0.05f },{ 0.11f, 0.03f, -0.52f },{ 0.12f, 0.00f, -0.96f },
};
// forward swing applied per bone while walking (opposite arm/leg)
static const float kSwing[B_COUNT] = {
    0, 0, 0, 0,
    0, -0.07f, -0.15f,  0, 0.07f, 0.15f,
    0,  0.12f,  0.25f,  0, -0.12f, -0.25f,
};
static void BuildEstimatedSkeleton(PedSnapshot& s, float swing) {
    for (int i = 0; i < B_COUNT; ++i) {
        float r = kEstimate[i][0];
        float f = kEstimate[i][1] + swing * kSwing[i];
        float u = kEstimate[i][2];
        s.bones[i].x = s.pos.x + s.right.x * r + s.fwd.x * f;
        s.bones[i].y = s.pos.y + s.right.y * r + s.fwd.y * f;
        s.bones[i].z = s.pos.z + u;
    }
}
static bool ValidSkeleton(const PedSnapshot& s) {
    for (int i = 0; i < B_COUNT; ++i) {
        const Vec3& b = s.bones[i];
        if (!std::isfinite(b.x) || !std::isfinite(b.y) || !std::isfinite(b.z)) return false;
        float dx = b.x - s.pos.x, dy = b.y - s.pos.y, dz = b.z - s.pos.z;
        if (dx * dx + dy * dy + dz * dz > 2.5f * 2.5f) return false;
    }
    float lf = (std::min)(s.bones[B_LFOOT].z, s.bones[B_RFOOT].z);
    if (s.bones[B_HEAD].z - s.bones[B_PELVIS].z < 0.25f) return false;
    if (s.bones[B_NECK].z - s.bones[B_PELVIS].z < 0.15f) return false;
    if (s.bones[B_HEAD].z < s.bones[B_NECK].z - 0.05f) return false;
    if (s.bones[B_PELVIS].z - lf < 0.25f) return false;
    return true;
}
// Full entity transform (rows: right, forward, up, position)
struct EntMat { Vec3 r, f, u, p; bool ok = false; };
static EntMat ReadEntMat(uintptr_t ped) {
    EntMat e;
    float m[16];
    if (!ReadBuffer(ped + off::EntityMatrix, m, sizeof(m))) return e;
    for (float v : m) if (!std::isfinite(v)) return e;
    float l = std::sqrt(m[4] * m[4] + m[5] * m[5]);
    if (!(l > 0.5f)) return e;
    e.r = Vec3{ m[0], m[1], m[2] };
    e.f = Vec3{ m[4], m[5], m[6] };
    e.u = Vec3{ m[8], m[9], m[10] };
    e.p = Vec3{ m[12], m[13], m[14] };
    e.ok = true;
    return e;
}
static bool ChainBase(uintptr_t ped, int chain, uintptr_t& base) {
    uintptr_t f = ReadMem<uintptr_t>(ped + g_fragOff);
    if (!IsValidPtr(f)) return false;
    if (chain == 1) { base = f + g_skelO1 + g_skelO2; return true; }
    uintptr_t s = ReadMem<uintptr_t>(f + g_skelO1);
    if (!IsValidPtr(s)) return false;
    if (chain == 0) { base = s + g_skelO2; return true; }
    uintptr_t m = ReadMem<uintptr_t>(s + g_skelO2);
    if (!IsValidPtr(m)) return false;
    base = m;
    return true;
}
static bool DecodeBone(const uint8_t* buf, size_t slot, int layout, int space, const EntMat& em, Vec3& out) {
    size_t o = slot * (size_t)g_skelStride;
    size_t ox, oy, oz;
    if (layout == 0) { ox = (size_t)g_skelTrans; oy = ox + 0x10; oz = ox + 0x20; }
    else { ox = 0x30; oy = 0x34; oz = 0x38; }
    float x, y, z;
    std::memcpy(&x, buf + o + ox, 4);
    std::memcpy(&y, buf + o + oy, 4);
    std::memcpy(&z, buf + o + oz, 4);
    if (space == 0) { out = Vec3{ x, y, z }; return true; }
    if (!em.ok) return false;
    out.x = em.p.x + em.r.x * x + em.f.x * y + em.u.x * z;
    out.y = em.p.y + em.r.y * x + em.f.y * y + em.u.y * z;
    out.z = em.p.z + em.r.z * x + em.f.z * y + em.u.z * z;
    return true;
}
// Slot-agnostic sanity check: the first `slots` matrices must look like one human-sized skeleton.
static bool ComboSane(const uint8_t* buf, int slots, int layout, int space, const EntMat& em, const Vec3& pos) {
    int good = 0;
    float zmin = 1e9f, zmax = -1e9f;
    for (int i = 0; i < slots; ++i) {
        Vec3 v;
        if (!DecodeBone(buf, (size_t)i, layout, space, em, v)) return false;
        if (!std::isfinite(v.x) || !std::isfinite(v.y) || !std::isfinite(v.z)) continue;
        float dx = v.x - pos.x, dy = v.y - pos.y, dz = v.z - pos.z;
        if (dx * dx + dy * dy + dz * dz > 2.5f * 2.5f) continue;
        ++good;
        zmin = (std::min)(zmin, v.z);
        zmax = (std::max)(zmax, v.z);
    }
    return good * 10 >= slots * 8 && (zmax - zmin) > 1.0f;
}
static bool ReadPedBones(uintptr_t ped, PedSnapshot& s, const EntMat& em) {
    const int kSanity = 48;
    int maxSlot = kSanity - 1;
    for (int i = 0; i < B_COUNT; ++i) maxSlot = (std::max)(maxSlot, g_boneSlot[i]);
    size_t need = (size_t)maxSlot * (size_t)g_skelStride + 0x40;
    static uint8_t buf[0x4400];
    if (need > sizeof(buf)) return false;
    int combo = g_boneForce >= 0 ? g_boneForce : g_boneFound;
    if (combo < 0) {                                  // auto-detect (throttled)
        ULONGLONG now = GetTickCount64();
        if (now - g_boneLastSearch < 750) return false;
        g_boneLastSearch = now;
        for (int c = 0; c < 12; ++c) {
            uintptr_t base;
            if (!ChainBase(ped, c / 4, base) || !ReadBuffer(base, buf, need)) continue;
            if (ComboSane(buf, kSanity, (c >> 1) & 1, c & 1, em, s.pos)) {
                g_boneFound = combo = c;
                std::printf("[+] Skeleton layout detected: chain %d, layout %d, %s space\n",
                    c / 4, (c >> 1) & 1, (c & 1) ? "local" : "world");
                break;
            }
        }
        if (combo < 0) return false;
    }
    uintptr_t base;
    if (!ChainBase(ped, combo / 4, base) || !ReadBuffer(base, buf, need)) return false;
    int layout = (combo >> 1) & 1, space = combo & 1;
    if (g_boneForce < 0 && !ComboSane(buf, kSanity, layout, space, em, s.pos)) {
        if (++g_boneFailStreak > 300) { g_boneFound = -1; g_boneFailStreak = 0; }
        return false;
    }
    g_boneFailStreak = 0;
    for (int i = 0; i < B_COUNT; ++i)
        if (!DecodeBone(buf, (size_t)g_boneSlot[i], layout, space, em, s.bones[i])) return false;
    return ValidSkeleton(s);
}
static void FillBones(uintptr_t ped, PedSnapshot& s, const EntMat& em) {
    s.phase = (float)((ped >> 4) & 63);
    s.realBones = !g_cfg.skelEstimate && s.dist < 150.f && ReadPedBones(ped, s, em);
    if (s.realBones) return;
    Vec3 v = ReadMem<Vec3>(ped + off::Velocity);
    float sp = std::sqrt(v.x * v.x + v.y * v.y);
    if (!std::isfinite(sp) || sp > 20.f) sp = 0.f;
    float clk = (float)std::fmod((double)GetTickCount64() * 0.001, 6283.0);
    float swing = std::sin(clk * (3.f + sp * 1.5f) + s.phase) * ClampF(sp / 2.5f, 0.f, 1.f);
    BuildEstimatedSkeleton(s, swing);
}
// ============================================================================
// LIVE GAME / DEMO DATA
// ============================================================================
static Vec3 ReadPedPosition(uintptr_t ped) {
    uintptr_t nav = ReadMem<uintptr_t>(ped + off::Navigation);
    if (IsValidPtr(nav)) return ReadMem<Vec3>(nav + off::NavPos);
    return ReadMem<Vec3>(ped + off::PosFallback);
}
static void UpdateLiveGame() {
    uintptr_t vp = ReadMem<uintptr_t>(g_base + off::Viewport);
    g_matrixOk = IsValidPtr(vp) && ReadBuffer(vp + off::ViewMatrix, g_viewMatrix, sizeof(g_viewMatrix));
    uintptr_t world = ReadMem<uintptr_t>(g_base + off::World);
    uintptr_t lp = IsValidPtr(world) ? ReadMem<uintptr_t>(world + off::LocalPlayer) : 0;
    g_localPed = IsValidPtr(lp) ? lp : 0;
    static bool godPrev = false;
    static ULONGLONG lastRepair = 0;
    ULONGLONG now = GetTickCount64();
    if (g_localPed) {
        g_myPos = ReadPedPosition(g_localPed);
        g_status.hp = ReadMem<float>(g_localPed + off::Health);
        g_status.maxHp = ReadMem<float>(g_localPed + off::MaxHealth, 200.f);
        if (g_status.maxHp < 100.f || g_status.maxHp > 2000.f) g_status.maxHp = 200.f;
        g_status.armor = ReadMem<float>(g_localPed + off::Armor);
        uintptr_t veh = ReadMem<uintptr_t>(g_localPed + off::LastVehicle);
        if (IsValidPtr(veh)) {
            g_status.inVehicle = true;
            g_status.vehHp = ReadMem<float>(veh + off::VehHealth);
            g_status.vehEngHp = ReadMem<float>(veh + off::EngineHealth);
            if (g_cfg.vehRepair && now - lastRepair > 100) {
                lastRepair = now;
                WriteMem<float>(veh + off::VehHealth, 1000.f);
                WriteMem<float>(veh + off::EngineHealth, 1000.f);
                WriteMem<float>(veh + off::BodyHealth, 1000.f);
            }
        }
        else g_status.inVehicle = false;
        if (g_cfg.godmode) {
            WriteMem<float>(g_localPed + off::Health, g_status.maxHp);
            WriteMem<float>(g_localPed + off::Armor, 100.f);
            WriteMem<uint8_t>(g_localPed + off::GodFlag, 1);
        }
        else if (godPrev) {
            WriteMem<uint8_t>(g_localPed + off::GodFlag, 0);
        }
        godPrev = g_cfg.godmode;
        if (g_cfg.stamina) {
            uintptr_t pi = ReadMem<uintptr_t>(g_localPed + off::PlayerInfo);
            if (IsValidPtr(pi)) WriteMem<float>(pi + off::Stamina, 100.f);
        }
    }
    std::vector<PedSnapshot> list;
    uintptr_t replay = ReadMem<uintptr_t>(g_base + off::ReplayInterface);
    uintptr_t pIf = IsValidPtr(replay) ? ReadMem<uintptr_t>(replay + off::PedInterface) : 0;
    uintptr_t pList = IsValidPtr(pIf) ? ReadMem<uintptr_t>(pIf + off::PedList) : 0;
    int pMax = IsValidPtr(pIf) ? ReadMem<int>(pIf + off::PedMax) : 0;
    bool listOk = IsValidPtr(pList) && pMax > 0 && pMax <= 1024;
    if (listOk) {
        for (int i = 0; i < pMax; ++i) {
            uintptr_t ped = ReadMem<uintptr_t>(pList + (uintptr_t)i * off::PedStride);
            if (!IsValidPtr(ped) || ped == g_localPed) continue;
            float hp = ReadMem<float>(ped + off::Health);
            if (hp <= 100.f || hp > 2000.f) continue;
            PedSnapshot s;
            s.pos = ReadPedPosition(ped);
            s.hp = hp;
            s.maxHp = ReadMem<float>(ped + off::MaxHealth, 200.f);
            if (s.maxHp < 100.f || s.maxHp > 2000.f) s.maxHp = 200.f;
            s.armor = ReadMem<float>(ped + off::Armor);
            float dx = s.pos.x - g_myPos.x, dy = s.pos.y - g_myPos.y, dz = s.pos.z - g_myPos.z;
            s.dist = std::sqrt(dx * dx + dy * dy + dz * dz);
            if (s.dist <= (float)g_cfg.maxDist) {
                EntMat em = ReadEntMat(ped);
                if (em.ok) {
                    float l = std::sqrt(em.f.x * em.f.x + em.f.y * em.f.y);
                    s.fwd = Vec3{ em.f.x / l, em.f.y / l, 0.f };
                    s.right = Vec3{ s.fwd.y, -s.fwd.x, 0.f };
                }
                if (g_cfg.skeleton || g_cfg.headDot) FillBones(ped, s, em);
                list.push_back(s);
            }
        }
    }
    g_peds = std::move(list);
    g_status.pedCount = (int)g_peds.size();
    g_status.skelReal = g_status.skelEst = 0;
    for (const auto& p : g_peds) (p.realBones ? g_status.skelReal : g_status.skelEst)++;
    static ULONGLONG lastDbg = 0;
    if (now - lastDbg > 1000) {
        lastDbg = now;
        std::printf("world=%llx lp=%llx pedIf=%llx list=%llx max=%d shown=%d matrix=%d bones=%d/%d %s\n",
            (unsigned long long)world, (unsigned long long)g_localPed, (unsigned long long)pIf,
            (unsigned long long)pList, pMax, g_status.pedCount, g_matrixOk ? 1 : 0,
            g_status.skelReal, g_status.skelEst,
            (g_localPed && listOk) ? "OK" : "INVALID");
    }
}
static void UpdateDemo(float t) {
    // Pinhole camera at (0,0,1.7) looking +Y, Z up. Matches the "normal" layout in WorldToScreen.
    float fovY = 70.f * 3.14159265f / 180.f;
    float aspect = (float)g_sw / (float)g_sh;
    float h = 1.f / std::tan(fovY * 0.5f);
    float w = h / aspect;
    std::fill(std::begin(g_viewMatrix), std::end(g_viewMatrix), 0.f);
    g_viewMatrix[0] = w;            // clipX = x * w
    g_viewMatrix[9] = h;            // clipY = (z - 1.7) * h
    g_viewMatrix[13] = -1.7f * h;
    g_viewMatrix[7] = 1.f;          // clipW = y (depth)
    g_matrixOk = true;
    g_myPos = Vec3{ 0.f, 0.f, 1.7f };
    std::vector<PedSnapshot> list;
    for (int i = 0; i < 4; ++i) {
        PedSnapshot p;
        float o = (float)i * 1.57f;
        p.pos.x = std::sin(t * 0.8f + o) * 4.f + ((float)i - 1.5f) * 4.f;
        p.pos.y = 12.f + (float)i * 16.f + std::cos(t * 0.5f + o) * 3.f;
        p.pos.z = 0.f;
        p.hp = 130.f + 70.f * (0.5f + 0.5f * std::sin(t + (float)i));
        p.maxHp = 200.f;
        p.armor = (i % 2) ? 60.f : 0.f;
        p.dist = std::sqrt(p.pos.x * p.pos.x + p.pos.y * p.pos.y);
        float hdg = t * 0.6f + o;
        p.fwd = Vec3{ std::sin(hdg), std::cos(hdg), 0.f };
        p.right = Vec3{ std::cos(hdg), -std::sin(hdg), 0.f };
        p.realBones = false;
        BuildEstimatedSkeleton(p, std::sin(t * 4.f + o) * 0.9f);
        if (p.dist <= (float)g_cfg.maxDist) list.push_back(p);
    }
    g_status.hp = 200.f; g_status.maxHp = 200.f; g_status.armor = 100.f;
    g_status.vehHp = 0.f; g_status.vehEngHp = 0.f;
    g_status.inVehicle = false;
    g_peds = std::move(list);
    g_status.pedCount = (int)g_peds.size();
    g_status.skelReal = 0; g_status.skelEst = g_status.pedCount;
    g_localPed = 0;
}
// ============================================================================
// GRAPHICS HELPERS
// ============================================================================
static Graphics* g_gfx = nullptr;
static Font* g_fReg = nullptr;
static Font* g_fBold = nullptr;
static Font* g_fTitle = nullptr;
static Font* g_fSmall = nullptr;
static Font* g_fMono = nullptr;
static const Color C_BG(246, 14, 15, 20);
static const Color C_SIDE(255, 10, 11, 15);
static const Color C_CARD(255, 24, 26, 35);
static const Color C_ROW(255, 22, 24, 32);
static const Color C_ROWH(255, 31, 34, 46);
static const Color C_TXT(255, 228, 231, 240);
static const Color C_DIM(255, 140, 146, 163);
static const Color C_WHITE(255, 255, 255, 255);
static void GFill(const Color& c, float x, float y, float w, float h) {
    SolidBrush b(c); g_gfx->FillRectangle(&b, x, y, w, h);
}
static void GStroke(const Color& c, float x, float y, float w, float h, float t = 1.f) {
    Pen p(c, t); g_gfx->DrawRectangle(&p, x, y, w, h);
}
static void RRPath(GraphicsPath& p, float x, float y, float w, float h, float r) {
    float d = r * 2.f;
    if (d > w) d = w;
    if (d > h) d = h;
    p.AddArc(x, y, d, d, 180.f, 90.f);
    p.AddArc(x + w - d, y, d, d, 270.f, 90.f);
    p.AddArc(x + w - d, y + h - d, d, d, 0.f, 90.f);
    p.AddArc(x, y + h - d, d, d, 90.f, 90.f);
    p.CloseFigure();
}
static void FillRR(const Color& c, float x, float y, float w, float h, float r) {
    GraphicsPath p; RRPath(p, x, y, w, h, r);
    SolidBrush b(c); g_gfx->FillPath(&b, &p);
}
static void StrokeRR(const Color& c, float x, float y, float w, float h, float r, float t = 1.f) {
    GraphicsPath p; RRPath(p, x, y, w, h, r);
    Pen pen(c, t); g_gfx->DrawPath(&pen, &p);
}
static void Txt(const wchar_t* s, float x, float y, Font* f, const Color& c) {
    SolidBrush b(c); g_gfx->DrawString(s, -1, f, PointF(x, y), &b);
}
static void TxtAlign(const wchar_t* s, float x, float y, float w, float h, Font* f, const Color& c,
    StringAlignment ha) {
    SolidBrush b(c);
    StringFormat sf;
    sf.SetAlignment(ha);
    sf.SetLineAlignment(StringAlignmentCenter);
    sf.SetFormatFlags(StringFormatFlagsNoWrap);
    sf.SetTrimming(StringTrimmingEllipsisCharacter);
    g_gfx->DrawString(s, -1, f, RectF(x, y, w, h), &sf, &b);
}
static bool Hit(float x, float y, float w, float h) {
    return g_menuOpen && g_mouse.x >= x && g_mouse.x < x + w && g_mouse.y >= y && g_mouse.y < y + h;
}
// ============================================================================
// LUA 5.4 EXECUTOR
// ============================================================================
struct LuaScript { std::string name; fs::path path; int sid = 0; };
enum CbKind { CB_FRAME = 0, CB_TICK = 1, CB_KEY = 2 };
struct LuaCb { int sid; int kind; int ref; int interval; ULONGLONG next; int vk; bool prev; bool dead; };
static const int kConsoleSid = 1;
static lua_State* g_L = nullptr;
static std::vector<LuaScript> g_scripts;
static std::vector<std::string> g_luaLogs;
static std::vector<LuaCb> g_cbs;
static ULONGLONG g_deadline = ~0ULL;
static int g_curSid = 0;
static int g_nextSid = 1;
static int g_consoleEnv = LUA_NOREF;
static bool g_inFrame = false;
static fs::path g_scriptsDir;
static void LogLua(const std::string& m) {
    g_luaLogs.push_back(m);
    if (g_luaLogs.size() > 80) g_luaLogs.erase(g_luaLogs.begin());
    std::cout << "[Lua] " << m << "\n";
}
static void ArmDeadline(ULONGLONG ms) { g_deadline = GetTickCount64() + ms; }
static void LuaHook(lua_State* L, lua_Debug*) {
    if (GetTickCount64() > g_deadline) luaL_error(L, "script timed out");
}
static bool ScriptActive(int sid) {
    if (!sid) return false;
    for (const auto& c : g_cbs) if (!c.dead && c.sid == sid) return true;
    return false;
}
static int ActiveScriptCount() {
    std::vector<int> seen;
    for (const auto& c : g_cbs) {
        if (c.dead || c.sid == kConsoleSid) continue;
        if (std::find(seen.begin(), seen.end(), c.sid) == seen.end()) seen.push_back(c.sid);
    }
    return (int)seen.size();
}
static void StopScript(int sid) {
    if (!g_L || !sid) return;
    for (auto& c : g_cbs) {
        if (!c.dead && c.sid == sid) {
            luaL_unref(g_L, LUA_REGISTRYINDEX, c.ref);
            c.dead = true;
        }
    }
}
static void StopAllScripts() {
    for (auto& c : g_cbs) {
        if (!c.dead) { luaL_unref(g_L, LUA_REGISTRYINDEX, c.ref); c.dead = true; }
    }
}
static void SweepCbs() {
    g_cbs.erase(std::remove_if(g_cbs.begin(), g_cbs.end(), [](const LuaCb& c) { return c.dead; }), g_cbs.end());
}
// ---- bindings: mem.* ----
template <typename T> static int LuaRead(lua_State* L) {
    uintptr_t a = (uintptr_t)luaL_checkinteger(L, 1);
    T v{};
    if (!TryRead(a, v)) { lua_pushnil(L); return 1; }
    if constexpr (std::is_floating_point_v<T>) lua_pushnumber(L, (lua_Number)v);
    else lua_pushinteger(L, (lua_Integer)v);
    return 1;
}
template <typename T> static int LuaWrite(lua_State* L) {
    uintptr_t a = (uintptr_t)luaL_checkinteger(L, 1);
    T v;
    if constexpr (std::is_floating_point_v<T>) v = (T)luaL_checknumber(L, 2);
    else v = (T)luaL_checkinteger(L, 2);
    lua_pushboolean(L, WriteMem<T>(a, v));
    return 1;
}
static int l_mem_read_str(lua_State* L) {
    uintptr_t a = (uintptr_t)luaL_checkinteger(L, 1);
    int mx = ClampI(luaL_optinteger(L, 2, 64), 1, 1024);
    char buf[1025];
    if (!ReadBuffer(a, buf, (size_t)mx)) { lua_pushnil(L); return 1; }
    int n = 0;
    while (n < mx && buf[n]) ++n;
    lua_pushlstring(L, buf, (size_t)n);
    return 1;
}
static int l_mem_read_vec3(lua_State* L) {
    uintptr_t a = (uintptr_t)luaL_checkinteger(L, 1);
    Vec3 v;
    if (!TryRead(a, v)) { lua_pushnil(L); return 1; }
    lua_pushnumber(L, v.x); lua_pushnumber(L, v.y); lua_pushnumber(L, v.z);
    return 3;
}
static int l_mem_base(lua_State* L) { lua_pushinteger(L, (lua_Integer)g_base); return 1; }
static int l_mem_live(lua_State* L) { lua_pushboolean(L, !g_demoMode && g_hProcess != nullptr); return 1; }
// ---- print / callbacks ----
static int l_print(lua_State* L) {
    int n = lua_gettop(L);
    luaL_Buffer b;
    luaL_buffinit(L, &b);
    for (int i = 1; i <= n; ++i) {
        luaL_tolstring(L, i, nullptr);
        luaL_addvalue(&b);
        if (i < n) luaL_addstring(&b, "  ");
    }
    luaL_pushresult(&b);
    LogLua(lua_tostring(L, -1));
    return 0;
}
static int l_log(lua_State* L) {
    LogLua(luaL_checkstring(L, 1));
    return 0;
}
static int l_now(lua_State* L) { lua_pushinteger(L, (lua_Integer)GetTickCount64()); return 1; }
static int AddCb(lua_State* L, int kind, int fnIdx, int interval, int vk) {
    if (g_cbs.size() >= 256) return luaL_error(L, "too many callbacks");
    luaL_checktype(L, fnIdx, LUA_TFUNCTION);
    lua_pushvalue(L, fnIdx);
    int ref = luaL_ref(L, LUA_REGISTRYINDEX);
    LuaCb c{ g_curSid, kind, ref, interval, GetTickCount64(), vk, false, false };
    g_cbs.push_back(c);
    return 0;
}
static int l_on_frame(lua_State* L) { return AddCb(L, CB_FRAME, 1, 0, 0); }
static int l_on_tick(lua_State* L) {
    int ms = ClampI(luaL_checkinteger(L, 1), 10, 3600000);
    return AddCb(L, CB_TICK, 2, ms, 0);
}
static int l_on_key(lua_State* L) {
    int vk = ClampI(luaL_checkinteger(L, 1), 1, 255);
    return AddCb(L, CB_KEY, 2, 0, vk);
}
// ---- game.* ----
static int l_game_mode(lua_State* L) { lua_pushstring(L, g_demoMode ? "demo" : "live"); return 1; }
static int l_game_build(lua_State* L) { lua_pushinteger(L, g_build); return 1; }
static int l_game_local_ped(lua_State* L) { lua_pushinteger(L, (lua_Integer)g_localPed); return 1; }
static int l_game_player(lua_State* L) {
    lua_newtable(L);
    lua_pushnumber(L, g_status.hp);        lua_setfield(L, -2, "hp");
    lua_pushnumber(L, g_status.hp);        lua_setfield(L, -2, "health");
    lua_pushnumber(L, g_status.maxHp);     lua_setfield(L, -2, "maxhp");
    lua_pushnumber(L, g_status.armor);     lua_setfield(L, -2, "armor");
    lua_pushnumber(L, g_myPos.x);          lua_setfield(L, -2, "x");
    lua_pushnumber(L, g_myPos.y);          lua_setfield(L, -2, "y");
    lua_pushnumber(L, g_myPos.z);          lua_setfield(L, -2, "z");
    lua_pushboolean(L, g_status.inVehicle); lua_setfield(L, -2, "in_vehicle");
    return 1;
}
static int l_game_peds(lua_State* L) {
    lua_newtable(L);
    int idx = 1;
    for (const auto& p : g_peds) {
        lua_newtable(L);
        lua_pushnumber(L, p.pos.x); lua_setfield(L, -2, "x");
        lua_pushnumber(L, p.pos.y); lua_setfield(L, -2, "y");
        lua_pushnumber(L, p.pos.z); lua_setfield(L, -2, "z");
        lua_pushnumber(L, p.hp);    lua_setfield(L, -2, "hp");
        lua_pushnumber(L, p.maxHp); lua_setfield(L, -2, "maxhp");
        lua_pushnumber(L, p.armor); lua_setfield(L, -2, "armor");
        lua_pushnumber(L, p.dist);  lua_setfield(L, -2, "dist");
        lua_rawseti(L, -2, idx++);
    }
    return 1;
}
static int l_w2s(lua_State* L) {
    Vec3 w{ (float)luaL_checknumber(L, 1), (float)luaL_checknumber(L, 2), (float)luaL_checknumber(L, 3) };
    Vec2 s;
    if (!WorldToScreen(w, s)) { lua_pushnil(L); return 1; }
    lua_pushnumber(L, s.x); lua_pushnumber(L, s.y);
    return 2;
}
// ---- game.bone_* (skeleton tuning) ----
// game.bone_slot(bone, slot)             bone 0..15 (head, neck, chest, pelvis, Lsho, Lelb, Lhand,
//                                        Rsho, Relb, Rhand, Lhip, Lknee, Lfoot, Rhip, Rknee, Rfoot)
// game.bone_layout(frag, o1, o2, stride, trans)   all optional (nil keeps current value)
// game.bone_combo(chain, layout, space)  force a combination; game.bone_combo(-1) = auto-detect
// game.bone_info()                       -> found combo (or nil), forced combo (or nil)
// game.bone_dump([ped], [count])         list slot offsets relative to the ped origin
static int l_game_bone_slot(lua_State* L) {
    int b = ClampI(luaL_checkinteger(L, 1), 0, B_COUNT - 1);
    g_boneSlot[b] = ClampI(luaL_checkinteger(L, 2), 0, 250);
    return 0;
}
static int l_game_bone_layout(lua_State* L) {
    if (!lua_isnoneornil(L, 1)) g_fragOff = (uintptr_t)luaL_checkinteger(L, 1);
    if (!lua_isnoneornil(L, 2)) g_skelO1 = (uintptr_t)luaL_checkinteger(L, 2);
    if (!lua_isnoneornil(L, 3)) g_skelO2 = (uintptr_t)luaL_checkinteger(L, 3);
    if (!lua_isnoneornil(L, 4)) g_skelStride = (uintptr_t)ClampI(luaL_checkinteger(L, 4), 0x40, 0x100);
    if (!lua_isnoneornil(L, 5)) g_skelTrans = (uintptr_t)ClampI(luaL_checkinteger(L, 5), 0, 0x10);
    g_boneFound = -1; g_boneFailStreak = 0; g_boneLastSearch = 0;
    return 0;
}
static int l_game_bone_combo(lua_State* L) {
    int chain = (int)luaL_checkinteger(L, 1);
    if (chain < 0) { g_boneForce = -1; g_boneFound = -1; g_boneLastSearch = 0; return 0; }
    int layout = ClampI(luaL_optinteger(L, 2, 0), 0, 1);
    int space = ClampI(luaL_optinteger(L, 3, 0), 0, 1);
    g_boneForce = ClampI(chain, 0, 2) * 4 + layout * 2 + space;
    return 0;
}
static int l_game_bone_info(lua_State* L) {
    auto push = [&](int c) {
        if (c < 0) lua_pushnil(L); else lua_pushfstring(L, "chain %d layout %d %s", c / 4, (c >> 1) & 1, (c & 1) ? "local" : "world");
        };
    push(g_boneFound);
    push(g_boneForce);
    return 2;
}
static int l_game_bone_dump(lua_State* L) {
    uintptr_t ped = (uintptr_t)luaL_optinteger(L, 1, (lua_Integer)g_localPed);
    int n = ClampI(luaL_optinteger(L, 2, 80), 1, 250);
    if (!ped || g_demoMode) return luaL_error(L, "bone_dump needs live mode and a valid ped");
    int combo = g_boneForce >= 0 ? g_boneForce : (g_boneFound >= 0 ? g_boneFound : 0);
    int layout = (combo >> 1) & 1, space = combo & 1;
    uintptr_t base;
    if (!ChainBase(ped, combo / 4, base)) return luaL_error(L, "skeleton pointer chain is unreadable");
    std::vector<uint8_t> buf((size_t)(n - 1) * (size_t)g_skelStride + 0x40);
    if (!ReadBuffer(base, buf.data(), buf.size())) return luaL_error(L, "cannot read matrices at 0x%llx", (unsigned long long)base);
    EntMat em = ReadEntMat(ped);
    Vec3 pos = ReadPedPosition(ped);
    LogLua("slot offsets from ped origin (head ~ +0.7, feet ~ -1.0); combo " + std::to_string(combo));
    for (int i = 0; i < n; ++i) {
        Vec3 v;
        if (!DecodeBone(buf.data(), (size_t)i, layout, space, em, v)) break;
        char line[96];
        std::snprintf(line, sizeof(line), "slot %3d   dx %+7.2f  dy %+7.2f  dz %+7.2f",
            i, v.x - pos.x, v.y - pos.y, v.z - pos.z);
        LogLua(line);
    }
    return 0;
}
// ---- cfg.* ----
struct CfgEntry { const char* name; int type; void* p; float lo, hi; };   // 0 bool, 1 int, 2 float
static CfgEntry g_cfgTable[] = {
    { "esp", 0, &g_cfg.esp, 0, 0 },{ "boxes", 0, &g_cfg.boxes, 0, 0 },
    { "bars", 0, &g_cfg.bars, 0, 0 },{ "dist", 0, &g_cfg.dist, 0, 0 },
    { "snap", 0, &g_cfg.snaplines, 0, 0 },{ "cross", 0, &g_cfg.crosshair, 0, 0 },
    { "mark", 0, &g_cfg.watermark, 0, 0 },{ "alt", 0, &g_cfg.altMatrix, 0, 0 },
    { "skel", 0, &g_cfg.skeleton, 0, 0 },{ "corner", 0, &g_cfg.cornerBox, 0, 0 },
    { "fill", 0, &g_cfg.boxFill, 0, 0 },{ "head", 0, &g_cfg.headDot, 0, 0 },
    { "hptext", 0, &g_cfg.hpText, 0, 0 },{ "fade", 0, &g_cfg.distFade, 0, 0 },
    { "skelest", 0, &g_cfg.skelEstimate, 0, 0 },
    { "god", 0, &g_cfg.godmode, 0, 0 },{ "stam", 0, &g_cfg.stamina, 0, 0 },
    { "repair", 0, &g_cfg.vehRepair, 0, 0 },{ "aim", 0, &g_cfg.aimbot, 0, 0 },
    { "thick", 1, &g_cfg.thickness, 1, 4 },{ "maxdist", 1, &g_cfg.maxDist, 25, 500 },
    { "aimfov", 2, &g_cfg.aimFov, 30, 400 },{ "aimsmooth", 2, &g_cfg.aimSmooth, 1, 20 },
    { "aimheight", 2, &g_cfg.aimHeight, -0.5f, 1.5f },
};
static CfgEntry* FindCfg(const char* n) {
    for (auto& e : g_cfgTable) if (std::strcmp(e.name, n) == 0) return &e;
    return nullptr;
}
static int l_cfg_get(lua_State* L) {
    CfgEntry* e = FindCfg(luaL_checkstring(L, 1));
    if (!e) { lua_pushnil(L); return 1; }
    if (e->type == 0) lua_pushboolean(L, *(bool*)e->p);
    else if (e->type == 1) lua_pushinteger(L, *(int*)e->p);
    else lua_pushnumber(L, *(float*)e->p);
    return 1;
}
static int l_cfg_set(lua_State* L) {
    CfgEntry* e = FindCfg(luaL_checkstring(L, 1));
    if (!e) { lua_pushboolean(L, 0); return 1; }
    if (e->type == 0) *(bool*)e->p = lua_toboolean(L, 2) != 0;
    else if (e->type == 1) *(int*)e->p = ClampI((long long)luaL_checknumber(L, 2), (int)e->lo, (int)e->hi);
    else *(float*)e->p = ClampF((float)luaL_checknumber(L, 2), e->lo, e->hi);
    lua_pushboolean(L, 1);
    return 1;
}
// ---- key.* ----
static bool InputOk() { return g_demoMode || g_gameFocused; }
static int l_key_down(lua_State* L) {
    int vk = ClampI(luaL_checkinteger(L, 1), 1, 255);
    lua_pushboolean(L, InputOk() && (GetAsyncKeyState(vk) & 0x8000) != 0);
    return 1;
}
static int l_key_pressed(lua_State* L) {
    static bool prev[256] = { false };
    int vk = ClampI(luaL_checkinteger(L, 1), 1, 255);
    bool d = InputOk() && (GetAsyncKeyState(vk) & 0x8000) != 0;
    bool r = d && !prev[vk];
    prev[vk] = d;
    lua_pushboolean(L, r);
    return 1;
}
// ---- draw.* (only valid inside on_frame) ----
static Color ColArg(lua_State* L, int i) {
    int r = ClampI(luaL_optinteger(L, i, 255), 0, 255);
    int g = ClampI(luaL_optinteger(L, i + 1, 255), 0, 255);
    int b = ClampI(luaL_optinteger(L, i + 2, 255), 0, 255);
    int a = ClampI(luaL_optinteger(L, i + 3, 255), 0, 255);
    return Color((BYTE)a, (BYTE)r, (BYTE)g, (BYTE)b);
}
static void NeedFrame(lua_State* L) {
    if (!g_inFrame || !g_gfx) luaL_error(L, "draw.* is only valid inside on_frame");
}
static int l_draw_text(lua_State* L) {
    NeedFrame(L);
    float x = (float)luaL_checknumber(L, 1), y = (float)luaL_checknumber(L, 2);
    const char* s = luaL_checkstring(L, 3);
    Color c = ColArg(L, 4);
    std::wstring w = Widen(s);
    Txt(w.c_str(), x, y, g_fSmall, c);
    return 0;
}
static int l_draw_line(lua_State* L) {
    NeedFrame(L);
    float x1 = (float)luaL_checknumber(L, 1), y1 = (float)luaL_checknumber(L, 2);
    float x2 = (float)luaL_checknumber(L, 3), y2 = (float)luaL_checknumber(L, 4);
    Color c = ColArg(L, 5);
    float t = (float)luaL_optnumber(L, 9, 1.0);
    Pen p(c, t); g_gfx->DrawLine(&p, x1, y1, x2, y2);
    return 0;
}
static int l_draw_rect(lua_State* L) {
    NeedFrame(L);
    float x = (float)luaL_checknumber(L, 1), y = (float)luaL_checknumber(L, 2);
    float w = (float)luaL_checknumber(L, 3), h = (float)luaL_checknumber(L, 4);
    Color c = ColArg(L, 5);
    float t = (float)luaL_optnumber(L, 9, 1.0);
    GStroke(c, x, y, w, h, t);
    return 0;
}
static int l_draw_fill(lua_State* L) {
    NeedFrame(L);
    float x = (float)luaL_checknumber(L, 1), y = (float)luaL_checknumber(L, 2);
    float w = (float)luaL_checknumber(L, 3), h = (float)luaL_checknumber(L, 4);
    Color c = ColArg(L, 5);
    GFill(c, x, y, w, h);
    return 0;
}
static int l_draw_circle(lua_State* L) {
    NeedFrame(L);
    float x = (float)luaL_checknumber(L, 1), y = (float)luaL_checknumber(L, 2);
    float r = (float)luaL_checknumber(L, 3);
    Color c = ColArg(L, 4);
    bool filled = lua_toboolean(L, 8) != 0;
    if (filled) { SolidBrush b(c); g_gfx->FillEllipse(&b, x - r, y - r, r * 2, r * 2); }
    else { Pen p(c, 1.f); g_gfx->DrawEllipse(&p, x - r, y - r, r * 2, r * 2); }
    return 0;
}
static int l_draw_screen(lua_State* L) {
    lua_pushinteger(L, g_sw); lua_pushinteger(L, g_sh);
    return 2;
}
static void NewEnv(lua_State* L) {
    lua_newtable(L);
    lua_newtable(L);
    lua_pushglobaltable(L);
    lua_setfield(L, -2, "__index");
    lua_setmetatable(L, -2);
}
static void SetFuncs(lua_State* L, const luaL_Reg* r) { luaL_setfuncs(L, r, 0); }
static void RegisterApi(lua_State* L) {
    lua_pushcfunction(L, l_print); lua_setglobal(L, "print");
    lua_pushcfunction(L, l_log);   lua_setglobal(L, "log");
    lua_pushcfunction(L, l_now);   lua_setglobal(L, "now");
    lua_pushcfunction(L, l_on_frame); lua_setglobal(L, "on_frame");
    lua_pushcfunction(L, l_on_tick);  lua_setglobal(L, "on_tick");
    lua_pushcfunction(L, l_on_key);   lua_setglobal(L, "on_key");
    static const luaL_Reg memFns[] = {
        { "read_u8", LuaRead<uint8_t> },{ "read_u16", LuaRead<uint16_t> },
        { "read_u32", LuaRead<uint32_t> },{ "read_u64", LuaRead<uint64_t> },
        { "read_i8", LuaRead<int8_t> },{ "read_i16", LuaRead<int16_t> },
        { "read_i32", LuaRead<int32_t> },{ "read_i64", LuaRead<int64_t> },
        { "read_f32", LuaRead<float> },{ "read_f64", LuaRead<double> },
        { "write_u8", LuaWrite<uint8_t> },{ "write_u16", LuaWrite<uint16_t> },
        { "write_u32", LuaWrite<uint32_t> },{ "write_u64", LuaWrite<uint64_t> },
        { "write_i8", LuaWrite<int8_t> },{ "write_i16", LuaWrite<int16_t> },
        { "write_i32", LuaWrite<int32_t> },{ "write_i64", LuaWrite<int64_t> },
        { "write_f32", LuaWrite<float> },{ "write_f64", LuaWrite<double> },
        { "read_str", l_mem_read_str },{ "read_vec3", l_mem_read_vec3 },
        { "base", l_mem_base },{ "live", l_mem_live },
        { nullptr, nullptr } };
    lua_newtable(L); SetFuncs(L, memFns); lua_setglobal(L, "mem");
    static const luaL_Reg gameFns[] = {
        { "mode", l_game_mode },{ "build", l_game_build },{ "local_ped", l_game_local_ped },
        { "player", l_game_player },{ "peds", l_game_peds },
        { "bone_slot", l_game_bone_slot },{ "bone_layout", l_game_bone_layout },
        { "bone_combo", l_game_bone_combo },{ "bone_info", l_game_bone_info },
        { "bone_dump", l_game_bone_dump },{ nullptr, nullptr } };
    lua_newtable(L); SetFuncs(L, gameFns);
    lua_newtable(L);
#define OFS(n) lua_pushinteger(L, (lua_Integer)off::n); lua_setfield(L, -2, #n);
    OFS(World) OFS(Viewport) OFS(Camera) OFS(CamGameplayDirector) OFS(ReplayInterface) OFS(PedPool)
        OFS(VehiclePool) OFS(NetworkPlayerMgr) OFS(NetworkObjectMgr) OFS(BlipList) OFS(Swapchain)
        OFS(AimCPed) OFS(PlayerNames) OFS(SkySettings) OFS(GameBuildString) OFS(RaycastXWord)
        OFS(StreamableTextureDict) OFS(IsSessionStarted) OFS(LocalPlayer) OFS(ViewMatrix)
        OFS(PlayerInfo) OFS(WeaponManager) OFS(Health) OFS(MaxHealth) OFS(Armor) OFS(GodFlag) OFS(Velocity)
        OFS(ConfigFlags) OFS(LastVehicle) OFS(ModelInfo) OFS(Navigation) OFS(NetObject) OFS(Intelligence)
        OFS(EntityType) OFS(BoneMatrix) OFS(SkelO1) OFS(SkelO2) OFS(SkelStride) OFS(SkelTrans)
        OFS(PlayerName) OFS(PlayerNetId) OFS(Stamina) OFS(EntityMatrix)
        OFS(PosFallback) OFS(NavPos) OFS(VehDriver) OFS(VehHandling) OFS(VehHealth) OFS(EngineHealth)
        OFS(EngineState) OFS(VehSpeed) OFS(Seatbelt) OFS(PetrolTank) OFS(BodyHealth) OFS(DoorLock)
        OFS(WpnRecoil) OFS(WpnSpread) OFS(WpnDamage) OFS(WpnAmmoType) OFS(WpnNameHash)
        OFS(PedInterface) OFS(VehicleInterface) OFS(PedList) OFS(PedMax) OFS(PedStride)
#undef OFS
        lua_setfield(L, -2, "offsets");
    lua_setglobal(L, "game");
    static const luaL_Reg cfgFns[] = { { "get", l_cfg_get },{ "set", l_cfg_set },{ nullptr, nullptr } };
    lua_newtable(L); SetFuncs(L, cfgFns); lua_setglobal(L, "cfg");
    static const luaL_Reg keyFns[] = { { "down", l_key_down },{ "pressed", l_key_pressed },{ nullptr, nullptr } };
    lua_newtable(L); SetFuncs(L, keyFns);
    {
        char nm[8];
        for (int i = 1; i <= 12; ++i) { std::snprintf(nm, sizeof(nm), "F%d", i); lua_pushinteger(L, VK_F1 + i - 1); lua_setfield(L, -2, nm); }
        for (int c = 'A'; c <= 'Z'; ++c) { nm[0] = (char)c; nm[1] = 0; lua_pushinteger(L, c); lua_setfield(L, -2, nm); }
        for (int i = 0; i <= 9; ++i) { std::snprintf(nm, sizeof(nm), "N%d", i); lua_pushinteger(L, '0' + i); lua_setfield(L, -2, nm); }
        struct { const char* n; int v; } ks[] = {
            { "INSERT", VK_INSERT },{ "DELETE", VK_DELETE },{ "HOME", VK_HOME },{ "END", VK_END },
            { "PGUP", VK_PRIOR },{ "PGDN", VK_NEXT },{ "UP", VK_UP },{ "DOWN", VK_DOWN },
            { "LEFT", VK_LEFT },{ "RIGHT", VK_RIGHT },{ "SPACE", VK_SPACE },{ "TAB", VK_TAB },
            { "ENTER", VK_RETURN },{ "ESC", VK_ESCAPE },{ "SHIFT", VK_SHIFT },{ "CTRL", VK_CONTROL },
            { "ALT", VK_MENU },{ "LMB", VK_LBUTTON },{ "RMB", VK_RBUTTON } };
        for (auto& k : ks) { lua_pushinteger(L, k.v); lua_setfield(L, -2, k.n); }
    }
    lua_setglobal(L, "key");
    static const luaL_Reg drawFns[] = {
        { "text", l_draw_text },{ "line", l_draw_line },{ "rect", l_draw_rect },{ "fill", l_draw_fill },
        { "circle", l_draw_circle },{ "screen", l_draw_screen },{ "w2s", l_w2s },{ nullptr, nullptr } };
    lua_newtable(L); SetFuncs(L, drawFns); lua_setglobal(L, "draw");
}
static void InitLua() {
    if (g_L) lua_close(g_L);
    g_cbs.clear();
    g_L = luaL_newstate();
    lua_State* L = g_L;
    luaL_requiref(L, "_G", luaopen_base, 1);          lua_pop(L, 1);
    luaL_requiref(L, LUA_TABLIBNAME, luaopen_table, 1);   lua_pop(L, 1);
    luaL_requiref(L, LUA_STRLIBNAME, luaopen_string, 1);  lua_pop(L, 1);
    luaL_requiref(L, LUA_MATHLIBNAME, luaopen_math, 1);   lua_pop(L, 1);
    luaL_requiref(L, LUA_UTF8LIBNAME, luaopen_utf8, 1);   lua_pop(L, 1);
    luaL_requiref(L, LUA_COLIBNAME, luaopen_coroutine, 1); lua_pop(L, 1);
    luaL_requiref(L, LUA_OSLIBNAME, luaopen_os, 1);       lua_pop(L, 1);
    // sandbox: no file loading, no process control
    lua_pushnil(L); lua_setglobal(L, "dofile");
    lua_pushnil(L); lua_setglobal(L, "loadfile");
    lua_getglobal(L, "os");
    if (lua_istable(L, -1)) {
        const char* bad[] = { "execute", "exit", "remove", "rename", "tmpname", "getenv", "setlocale" };
        for (const char* b : bad) { lua_pushnil(L); lua_setfield(L, -2, b); }
    }
    lua_pop(L, 1);
    RegisterApi(L);
    lua_sethook(L, LuaHook, LUA_MASKCOUNT, 10000);
    NewEnv(L);
    g_consoleEnv = luaL_ref(L, LUA_REGISTRYINDEX);
    g_nextSid = kConsoleSid + 1;
}
static int StartScript(const std::string& name, const std::string& code) {
    lua_State* L = g_L;
    int top = lua_gettop(L);
    std::string chunk = "@" + name;
    if (luaL_loadbufferx(L, code.data(), code.size(), chunk.c_str(), "t") != LUA_OK) {
        const char* m = lua_tostring(L, -1);
        LogLua(std::string("load error: ") + (m ? m : "?"));
        lua_settop(L, top);
        return 0;
    }
    int sid = g_nextSid++;
    NewEnv(L);
    lua_setupvalue(L, -2, 1);                 // _ENV of the chunk
    int prev = g_curSid; g_curSid = sid;
    ArmDeadline(1000);
    int rc = lua_pcall(L, 0, 0, 0);
    g_deadline = ~0ULL; g_curSid = prev;
    if (rc != LUA_OK) {
        const char* m = lua_tostring(L, -1);
        LogLua(std::string("error: ") + (m ? m : "?"));
        lua_settop(L, top);
        StopScript(sid);
        return 0;
    }
    lua_settop(L, top);
    return sid;
}
static void EvalConsole(const std::string& line) {
    lua_State* L = g_L;
    int top = lua_gettop(L);
    std::string withRet = "return " + line;
    if (luaL_loadbufferx(L, withRet.c_str(), withRet.size(), "=console", "t") != LUA_OK) {
        lua_pop(L, 1);
        if (luaL_loadbufferx(L, line.c_str(), line.size(), "=console", "t") != LUA_OK) {
            const char* m = lua_tostring(L, -1);
            LogLua(std::string("error: ") + (m ? m : "?"));
            lua_settop(L, top);
            return;
        }
    }
    lua_rawgeti(L, LUA_REGISTRYINDEX, g_consoleEnv);
    lua_setupvalue(L, -2, 1);
    g_curSid = kConsoleSid; ArmDeadline(1000);
    int rc = lua_pcall(L, 0, LUA_MULTRET, 0);
    g_deadline = ~0ULL; g_curSid = 0;
    if (rc != LUA_OK) {
        const char* m = lua_tostring(L, -1);
        LogLua(std::string("error: ") + (m ? m : "?"));
    }
    else {
        int n = lua_gettop(L) - top;
        if (n > 0) {                       // print results through the protected l_print
            lua_pushcfunction(L, l_print);
            lua_insert(L, top + 1);
            lua_pcall(L, n, 0, 0);
        }
    }
    lua_settop(L, top);
}
static void ScanScripts() {
    std::error_code ec;
    fs::create_directories(g_scriptsDir, ec);
    bool any = false;
    for (fs::directory_iterator it(g_scriptsDir, ec), end; !ec && it != end; it.increment(ec))
        if (it->path().extension() == ".lua") { any = true; break; }
    if (!any) {
        std::ofstream(g_scriptsDir / "example_esp.lua") <<
            R"LUA(-- Draws distance + HP labels above every ped.
on_frame(function()
  for _, p in ipairs(game.peds()) do
    local x, y = draw.w2s(p.x, p.y, p.z + 1.0)
    if x then
      draw.text(x - 28, y - 16, string.format("%.0fm  hp %.0f", p.dist, p.hp), 255, 255, 255, 255)
    end
  end
end)
)LUA";
        std::ofstream(g_scriptsDir / "example_trainer.lua") <<
            R"LUA(-- Press F6 to toggle auto-heal (story mode). Writes max health every 250 ms.
local on = false
on_key(key.F6, function()
  on = not on
  print("auto-heal:", on)
end)
on_tick(250, function()
  if not on then return end
  local ped = game.local_ped()
  if ped == 0 then return end
  local mx = mem.read_f32(ped + game.offsets.MaxHealth) or 200
  mem.write_f32(ped + game.offsets.Health, mx)
end)
)LUA";
    }
    std::vector<LuaScript> old = g_scripts;
    g_scripts.clear();
    for (fs::directory_iterator it(g_scriptsDir, ec), end; !ec && it != end; it.increment(ec)) {
        if (it->path().extension() != ".lua") continue;
        LuaScript s;
        s.name = it->path().filename().string();
        s.path = it->path();
        for (const auto& o : old) if (o.name == s.name) s.sid = o.sid;
        g_scripts.push_back(s);
    }
    std::sort(g_scripts.begin(), g_scripts.end(), [](const LuaScript& a, const LuaScript& b) { return a.name < b.name; });
}
static void RunListScript(size_t i) {
    if (i >= g_scripts.size()) return;
    LuaScript& s = g_scripts[i];
    if (s.sid) StopScript(s.sid);
    std::string code = ReadFileAll(s.path);
    if (code.empty()) { LogLua("cannot read " + s.name); s.sid = 0; return; }
    s.sid = StartScript(s.name, code);
    LogLua((s.sid ? "ran " : "failed ") + s.name);
}
static void StopListScript(size_t i) {
    if (i >= g_scripts.size()) return;
    StopScript(g_scripts[i].sid);
    LogLua("stopped " + g_scripts[i].name);
}
static void ExecClipboard() {
    std::string code = GetClipboardUtf8();
    if (code.empty()) { LogLua("clipboard is empty"); return; }
    if (StartScript("clipboard", code)) LogLua("clipboard script executed");
}
static bool CallCb(size_t idx, ULONGLONG ms) {
    lua_State* L = g_L;
    int sid = g_cbs[idx].sid, ref = g_cbs[idx].ref;
    int top = lua_gettop(L);
    lua_rawgeti(L, LUA_REGISTRYINDEX, ref);
    int prev = g_curSid; g_curSid = sid;
    ArmDeadline(ms);
    int rc = lua_pcall(L, 0, 0, 0);
    g_deadline = ~0ULL; g_curSid = prev;
    if (rc != LUA_OK) {
        const char* m = lua_tostring(L, -1);
        LogLua(std::string("script error: ") + (m ? m : "?"));
        lua_settop(L, top);
        StopScript(sid);
        return false;
    }
    lua_settop(L, top);
    return true;
}
static void RunTicksAndKeys() {
    ULONGLONG now = GetTickCount64();
    for (size_t i = 0; i < g_cbs.size(); ++i) {
        if (g_cbs[i].dead) continue;
        if (g_cbs[i].kind == CB_TICK) {
            if (now >= g_cbs[i].next) {
                g_cbs[i].next = now + (ULONGLONG)g_cbs[i].interval;
                CallCb(i, 100);
            }
        }
        else if (g_cbs[i].kind == CB_KEY) {
            bool d = InputOk() && (GetAsyncKeyState(g_cbs[i].vk) & 0x8000) != 0;
            bool edge = d && !g_cbs[i].prev;
            g_cbs[i].prev = d;
            if (edge) CallCb(i, 100);
        }
    }
    SweepCbs();
}
static void RunFrameCallbacks() {
    g_inFrame = true;
    for (size_t i = 0; i < g_cbs.size(); ++i)
        if (!g_cbs[i].dead && g_cbs[i].kind == CB_FRAME) CallCb(i, 50);
    g_inFrame = false;
    SweepCbs();
}
// ---- console (stdin) ----
static std::mutex g_conMx;
static std::deque<std::string> g_conQ;
static void ConsoleThread() {
    std::string line;
    while (std::getline(std::cin, line)) {
        std::lock_guard<std::mutex> lk(g_conMx);
        g_conQ.push_back(line);
    }
}
static int FindScriptByName(const std::string& n) {
    for (size_t i = 0; i < g_scripts.size(); ++i)
        if (g_scripts[i].name == n || g_scripts[i].name == n + ".lua") return (int)i;
    return -1;
}
static void HandleConsoleLine(std::string line) {
    while (!line.empty() && (line.back() == '\r' || line.back() == ' ' || line.back() == '\t')) line.pop_back();
    size_t s = 0; while (s < line.size() && (line[s] == ' ' || line[s] == '\t')) ++s;
    line.erase(0, s);
    if (line.empty()) return;
    if (line[0] != ':') { EvalConsole(line); return; }
    std::string cmd = line.substr(1), arg;
    size_t sp = cmd.find(' ');
    if (sp != std::string::npos) { arg = cmd.substr(sp + 1); cmd = cmd.substr(0, sp); }
    if (cmd == "help") {
        std::cout << "  :list  :run <name>  :stop <name>  :stopall  :scan  :clear   (anything else = Lua)\n"
            << "  skeleton tools: game.bone_dump()  game.bone_slot(bone, slot)  game.bone_info()  game.bone_combo(c,l,s)\n";
    }
    else if (cmd == "list") {
        for (auto& sc : g_scripts)
            std::cout << "  " << sc.name << (ScriptActive(sc.sid) ? "  [running]" : "") << "\n";
    }
    else if (cmd == "run") {
        int i = FindScriptByName(arg);
        if (i < 0) std::cout << "  no such script\n"; else RunListScript((size_t)i);
    }
    else if (cmd == "stop") {
        int i = FindScriptByName(arg);
        if (i < 0) std::cout << "  no such script\n"; else StopListScript((size_t)i);
    }
    else if (cmd == "stopall") { StopAllScripts(); LogLua("all scripts stopped"); }
    else if (cmd == "scan") { ScanScripts(); LogLua("rescanned scripts"); }
    else if (cmd == "clear") { g_luaLogs.clear(); }
    else std::cout << "  unknown command, try :help\n";
}
// ============================================================================
// CANVAS (premultiplied ARGB DIB + GDI+)
// ============================================================================
struct Canvas {
    HDC mem = nullptr; HBITMAP bmp = nullptr, old = nullptr;
    void* bits = nullptr; int w = 0, h = 0;
    Bitmap* bm = nullptr; Graphics* gr = nullptr;
    void Destroy() {
        delete gr; gr = nullptr;
        delete bm; bm = nullptr;
        if (mem) {
            if (old) SelectObject(mem, old);
            if (bmp) DeleteObject(bmp);
            DeleteDC(mem);
        }
        mem = nullptr; bmp = nullptr; old = nullptr; bits = nullptr; w = h = 0;
    }
    bool Create(int W, int H) {
        Destroy();
        if (W < 16 || H < 16) return false;
        HDC scr = GetDC(nullptr);
        mem = CreateCompatibleDC(scr);
        ReleaseDC(nullptr, scr);
        BITMAPINFO bi{};
        bi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
        bi.bmiHeader.biWidth = W;
        bi.bmiHeader.biHeight = -H;
        bi.bmiHeader.biPlanes = 1;
        bi.bmiHeader.biBitCount = 32;
        bi.bmiHeader.biCompression = BI_RGB;
        bmp = CreateDIBSection(mem, &bi, DIB_RGB_COLORS, &bits, nullptr, 0);
        if (!bmp || !bits) { Destroy(); return false; }
        old = (HBITMAP)SelectObject(mem, bmp);
        bm = new Bitmap(W, H, W * 4, PixelFormat32bppPARGB, (BYTE*)bits);
        gr = new Graphics(bm);
        gr->SetSmoothingMode(SmoothingModeAntiAlias);
        gr->SetTextRenderingHint(TextRenderingHintAntiAlias);
        w = W; h = H;
        return true;
    }
};
// ============================================================================
// ESP / HUD
// ============================================================================
static Color HpColor(float pct) {
    pct = ClampF(pct, 0.f, 1.f);
    return Color(255, (BYTE)(235 - 190 * pct), (BYTE)(60 + 150 * pct), 70);
}
static void TxtShadowC(const wchar_t* s, float cx, float y, const Color& c) {
    TxtAlign(s, cx - 40.f + 1.f, y + 1.f, 80.f, 14.f, g_fSmall, Color(c.GetA(), 0, 0, 0), StringAlignmentCenter);
    TxtAlign(s, cx - 40.f, y, 80.f, 14.f, g_fSmall, c, StringAlignmentCenter);
}
static void DrawBoxShape(Pen& pen, float x, float y, float w, float h) {
    if (!g_cfg.cornerBox) { g_gfx->DrawRectangle(&pen, x, y, w, h); return; }
    float lx = w * 0.30f, ly = (std::min)(h * 0.20f, w * 0.60f);
    g_gfx->DrawLine(&pen, x, y, x + lx, y);               g_gfx->DrawLine(&pen, x, y, x, y + ly);
    g_gfx->DrawLine(&pen, x + w, y, x + w - lx, y);       g_gfx->DrawLine(&pen, x + w, y, x + w, y + ly);
    g_gfx->DrawLine(&pen, x, y + h, x + lx, y + h);       g_gfx->DrawLine(&pen, x, y + h, x, y + h - ly);
    g_gfx->DrawLine(&pen, x + w, y + h, x + w - lx, y + h); g_gfx->DrawLine(&pen, x + w, y + h, x + w, y + h - ly);
}
static void DrawBar(float x, float y, float w, float h, float pct, const Color& c, float fade) {
    GFill(Color((BYTE)(200 * fade), 8, 8, 10), x - 1.f, y - 1.f, w + 2.f, h + 2.f);
    GFill(Color((BYTE)(120 * fade), 40, 42, 50), x, y, w, h);
    if (pct > 0.f)
        GFill(Color((BYTE)(c.GetA() * fade), c.GetR(), c.GetG(), c.GetB()), x, y + h * (1.f - pct), w, h * pct);
}
static void DrawESP() {
    if (!g_cfg.esp) return;
    // far-to-near so close targets draw on top
    std::vector<const PedSnapshot*> order;
    order.reserve(g_peds.size());
    for (const auto& p : g_peds) order.push_back(&p);
    std::sort(order.begin(), order.end(),
        [](const PedSnapshot* a, const PedSnapshot* b) { return a->dist > b->dist; });
    const float th = (float)g_cfg.thickness;
    Pen boxPen(ThemeColor(), th);
    Pen shadow(Color(150, 0, 0, 0), th + 2.f);
    Pen snapPen(Color(150, 220, 220, 230), 1.f);
    Pen skPen(Color(255, 255, 255, 255), (std::max)(1.f, th));
    Pen skShadow(Color(140, 0, 0, 0), (std::max)(1.f, th) + 2.f);
    skPen.SetLineCap(LineCapRound, LineCapRound, DashCapRound);
    skShadow.SetLineCap(LineCapRound, LineCapRound, DashCapRound);
    for (const PedSnapshot* pp : order) {
        const PedSnapshot& p = *pp;
        if (p.dist > (float)g_cfg.maxDist) continue;
        if (p.hp <= 100.f || p.hp > 2000.f) continue;
        float fade = 1.f;
        if (g_cfg.distFade) {
            float t = ClampF(p.dist / (float)g_cfg.maxDist, 0.f, 1.f);
            fade = 1.f - 0.6f * t * t;
        }
        auto A = [&](int a) { return (BYTE)ClampI((long long)(a * fade), 0, 255); };
        const bool haveBones = g_cfg.skeleton || g_cfg.headDot;
        // box extents: use real bones when available (accurate for crouch / ragdoll), else origin offsets
        Vec3 head3 = p.pos; head3.z += 0.85f;
        Vec3 feet3 = p.pos; feet3.z -= 1.0f;
        if (haveBones && p.realBones) {
            head3 = p.bones[B_HEAD]; head3.z += 0.13f;
            feet3 = p.bones[B_LFOOT];
            if (p.bones[B_RFOOT].z < feet3.z) feet3 = p.bones[B_RFOOT];
            feet3.z -= 0.08f;
        }
        Vec2 h2, f2;
        if (!WorldToScreen(head3, h2) || !WorldToScreen(feet3, f2)) continue;
        float bh = std::fabs(f2.y - h2.y);
        if (bh < 4.f || bh >(float)g_sh * 2.f) continue;
        float bw = bh / 2.3f;
        float cxm = (h2.x + f2.x) * 0.5f;
        float x = cxm - bw * 0.5f, y = (std::min)(h2.y, f2.y);
        if (x > g_sw || x + bw < 0.f || y > g_sh || y + bh < 0.f) continue;
        Color theme = ThemeColor();
        if (g_cfg.snaplines) {
            snapPen.SetColor(Color(A(150), theme.GetR(), theme.GetG(), theme.GetB()));
            g_gfx->DrawLine(&snapPen, g_sw * 0.5f, (float)g_sh, cxm, y + bh);
        }
        if (g_cfg.boxes) {
            if (g_cfg.boxFill) {
                float lowPct = ClampF((p.hp - 100.f) / (std::max)(1.f, p.maxHp - 100.f), 0.f, 1.f);
                SolidBrush fill(Color(A(26 + (int)(24 * (1.f - lowPct))), theme.GetR(), theme.GetG(), theme.GetB()));
                g_gfx->FillRectangle(&fill, x, y, bw, bh);
            }
            shadow.SetColor(Color(A(150), 0, 0, 0));
            boxPen.SetColor(Color(A(255), theme.GetR(), theme.GetG(), theme.GetB()));
            DrawBoxShape(shadow, x, y, bw, bh);
            DrawBoxShape(boxPen, x, y, bw, bh);
        }
        // skeleton
        Vec2 bs[B_COUNT];
        bool ok[B_COUNT] = {};
        if (haveBones)
            for (int i = 0; i < B_COUNT; ++i) ok[i] = WorldToScreen(p.bones[i], bs[i]);
        if (g_cfg.skeleton) {
            skShadow.SetColor(Color(A(140), 0, 0, 0));
            skPen.SetColor(Color(A(240), 255, 255, 255));
            for (const auto& l : kBoneLinks)
                if (ok[l[0]] && ok[l[1]]) g_gfx->DrawLine(&skShadow, bs[l[0]].x, bs[l[0]].y, bs[l[1]].x, bs[l[1]].y);
            for (const auto& l : kBoneLinks)
                if (ok[l[0]] && ok[l[1]]) g_gfx->DrawLine(&skPen, bs[l[0]].x, bs[l[0]].y, bs[l[1]].x, bs[l[1]].y);
        }
        if (g_cfg.headDot && ok[B_HEAD]) {
            float r = ClampF(bh * 0.055f, 2.f, 12.f);
            SolidBrush hb(Color(A(220), theme.GetR(), theme.GetG(), theme.GetB()));
            Pen ho(Color(A(220), 0, 0, 0), 1.f);
            g_gfx->FillEllipse(&hb, bs[B_HEAD].x - r, bs[B_HEAD].y - r, r * 2.f, r * 2.f);
            g_gfx->DrawEllipse(&ho, bs[B_HEAD].x - r, bs[B_HEAD].y - r, r * 2.f, r * 2.f);
        }
        // bars
        float hpPct = ClampF((p.hp - 100.f) / (std::max)(1.f, p.maxHp - 100.f), 0.f, 1.f);
        if (g_cfg.bars) {
            DrawBar(x - 6.f, y, 3.f, bh, hpPct, HpColor(hpPct), fade);
            if (p.armor > 0.f)
                DrawBar(x + bw + 3.f, y, 3.f, bh, ClampF(p.armor / 100.f, 0.f, 1.f), Color(255, 59, 130, 246), fade);
        }
        // text
        if (g_cfg.hpText) {
            wchar_t b[16];
            swprintf_s(b, L"%d%%", (int)(hpPct * 100.f + 0.5f));
            Color hc = HpColor(hpPct);
            TxtShadowC(b, cxm, y - 15.f, Color(A(255), hc.GetR(), hc.GetG(), hc.GetB()));
        }
        if (g_cfg.dist) {
            wchar_t b[16];
            swprintf_s(b, L"%dm", (int)p.dist);
            TxtShadowC(b, cxm, y + bh + 2.f, Color(A(255), 255, 255, 255));
        }
    }
}
static void DrawHud(float fps) {
    float cx = g_sw * 0.5f, cy = g_sh * 0.5f;
    if (g_cfg.crosshair) {
        Pen p(Color(220, 255, 255, 255), 1.5f);
        g_gfx->DrawLine(&p, cx - 8.f, cy, cx + 8.f, cy);
        g_gfx->DrawLine(&p, cx, cy - 8.f, cx, cy + 8.f);
    }
    if (g_cfg.aimbot && g_cfg.aimFovDraw) {
        Pen p(ThemeColor(110), 1.f);
        float r = g_cfg.aimFov;
        g_gfx->DrawEllipse(&p, cx - r, cy - r, r * 2.f, r * 2.f);
    }
    if (g_cfg.watermark) {
        wchar_t buf[128];
        swprintf_s(buf, L"NIGHTMAREPROJECT   %ls   %d fps", g_demoMode ? L"DEMO" : L"LIVE", (int)fps);
        FillRR(Color(190, 12, 13, 18), 14.f, 12.f, 290.f, 26.f, 6.f);
        GFill(ThemeColor(), 14.f, 16.f, 3.f, 18.f);
        Txt(buf, 26.f, 17.f, g_fBold, C_WHITE);
    }
}
// ============================================================================
// MENU WIDGETS (immediate mode, mouse + keyboard)
// ============================================================================
static float CW = 600.f; // DrawMenu adjusts this to the available panel width.
static int g_itemCounter = 0, g_itemCount = 1, g_sel = 0, g_activeSlider = -1;
static void FocusRing(bool focus, float x, float y, float w, float h) {
    if (focus) StrokeRR(ThemeColor(200), x, y, w, h, 6.f, 1.5f);
}
static bool UiToggle(float x, float y, const wchar_t* label, bool& v,
    const wchar_t* hint = nullptr, float width = -1.f) {
    int id = g_itemCounter++;
    const float rowW = width > 0.f ? width : CW;
    const float h = 34.f;
    bool hov = Hit(x, y, rowW, h), changed = false;
    if (hov && g_mClick) { v = !v; changed = true; g_sel = id; }
    else if (id == g_sel && (g_k.enter || g_k.left || g_k.right)) { v = !v; changed = true; }
    FillRR(hov ? C_ROWH : C_ROW, x, y, rowW, h, 6.f);
    FocusRing(id == g_sel, x, y, rowW, h);
    Txt(label, x + 14.f, y + 9.f, g_fReg, C_TXT);
    if (hint) TxtAlign(hint, x, y, rowW - 82.f, h, g_fSmall, C_DIM, StringAlignmentFar);
    float sx = x + rowW - 62.f, sy = y + 7.f;
    FillRR(v ? ThemeColor() : Color(255, 52, 56, 72), sx, sy, 56.f, 20.f, 10.f);
    TxtAlign(v ? L"ON" : L"OFF", sx + (v ? 3.f : 20.f), sy,
        v ? 27.f : 33.f, 20.f, g_fSmall, v ? C_WHITE : C_DIM, StringAlignmentCenter);
    SolidBrush knob(C_WHITE);
    g_gfx->FillEllipse(&knob, sx + (v ? 40.f : 3.f), sy + 4.f, 12.f, 12.f);
    return changed;
}
static bool UiSliderF(float x, float y, const wchar_t* label, float& v, float lo, float hi,
    const wchar_t* fmt, const wchar_t* unit = L"", float width = -1.f) {
    int id = g_itemCounter++;
    const float rowW = width > 0.f ? width : CW;
    const float h = 44.f;
    float bx = x + 14.f, bw = rowW - 28.f, by = y + 29.f;
    bool changed = false;
    if (!g_mDown) g_activeSlider = -1;
    if (g_mClick && Hit(x + 8.f, y + 18.f, rowW - 16.f, 24.f)) { g_activeSlider = id; g_sel = id; }
    if (g_activeSlider == id && g_mDown) {
        float t = ClampF(((float)g_mouse.x - bx) / bw, 0.f, 1.f);
        float nv = lo + t * (hi - lo);
        if (nv != v) { v = nv; changed = true; }
    }
    if (id == g_sel) {
        float step = (hi - lo) / 40.f;
        if (g_k.left) { v = (std::max)(lo, v - step); changed = true; }
        if (g_k.right) { v = (std::min)(hi, v + step); changed = true; }
    }
    v = ClampF(v, lo, hi);
    FillRR(Hit(x, y, rowW, h) ? C_ROWH : C_ROW, x, y, rowW, h, 6.f);
    FocusRing(id == g_sel, x, y, rowW, h);
    Txt(label, x + 14.f, y + 6.f, g_fReg, C_TXT);
    wchar_t num[32], buf[48];
    swprintf_s(num, fmt, v);
    swprintf_s(buf, L"%ls%ls", num, unit);
    TxtAlign(buf, x, y + 2.f, rowW - 14.f, 22.f, g_fReg, C_DIM, StringAlignmentFar);
    float pct = (v - lo) / (hi - lo);
    FillRR(Color(255, 46, 50, 64), bx, by, bw, 6.f, 3.f);
    FillRR(ThemeColor(), bx, by, (std::max)(6.f, bw * pct), 6.f, 3.f);
    SolidBrush kb(C_WHITE);
    g_gfx->FillEllipse(&kb, bx + bw * pct - 6.f, by - 3.f, 12.f, 12.f);
    return changed;
}
static bool UiSliderI(float x, float y, const wchar_t* label, int& v, int lo, int hi,
    const wchar_t* unit = L"", float width = -1.f) {
    float f = (float)v;
    if (UiSliderF(x, y, label, f, (float)lo, (float)hi, L"%.0f", unit, width)) {
        v = (int)std::lround(f);
        return true;
    }
    return false;
}
static bool UiButton(float x, float y, float w, float h, const wchar_t* label) {
    int id = g_itemCounter++;
    bool hov = Hit(x, y, w, h), clicked = false;
    if (hov && g_mClick) { clicked = true; g_sel = id; }
    else if (id == g_sel && g_k.enter) clicked = true;
    FillRR(hov ? Color(255, 48, 54, 72) : Color(255, 34, 37, 50), x, y, w, h, 6.f);
    StrokeRR(ThemeColor(hov || id == g_sel ? 230 : 110), x, y, w, h, 6.f, 1.f);
    TxtAlign(label, x, y, w, h, g_fReg, C_WHITE, StringAlignmentCenter);
    return clicked;
}
static void UiBar(float x, float y, float w, const wchar_t* label, float val, float mx, const Color& c) {
    wchar_t buf[48];
    swprintf_s(buf, L"%.0f / %.0f", val, mx);
    Txt(label, x, y, g_fReg, C_TXT);
    TxtAlign(buf, x, y - 2.f, w, 20.f, g_fSmall, C_DIM, StringAlignmentFar);
    FillRR(Color(255, 46, 50, 64), x, y + 22.f, w, 8.f, 4.f);
    float pct = ClampF(val / (std::max)(1.f, mx), 0.f, 1.f);
    if (pct > 0.f) FillRR(c, x, y + 22.f, (std::max)(8.f, w * pct), 8.f, 4.f);
}
static int UiScriptRow(float x, float y, float w, const LuaScript& s, bool active) {
    int id = g_itemCounter++;
    const float h = 28.f;
    float rx = x + w - 156.f, sx = x + w - 78.f;
    bool hov = Hit(x, y, w, h);
    int act = 0;
    if (g_mClick) {
        if (Hit(rx, y + 3.f, 70.f, h - 6.f)) { act = 1; g_sel = id; }
        else if (Hit(sx, y + 3.f, 70.f, h - 6.f)) { act = 2; g_sel = id; }
        else if (hov) g_sel = id;
    }
    if (id == g_sel && g_k.enter) act = active ? 2 : 1;
    FillRR(hov ? C_ROWH : C_ROW, x, y, w, h, 5.f);
    FocusRing(id == g_sel, x, y, w, h);
    SolidBrush dot(active ? Color(255, 34, 197, 94) : Color(255, 90, 95, 112));
    g_gfx->FillEllipse(&dot, x + 10.f, y + 10.f, 8.f, 8.f);
    std::wstring wn = Widen(s.name);
    TxtAlign(wn.c_str(), x + 26.f, y, w - 190.f, h, g_fReg, C_TXT, StringAlignmentNear);
    FillRR(Color(255, 34, 60, 48), rx, y + 3.f, 70.f, h - 6.f, 4.f);
    TxtAlign(L"Run", rx, y + 3.f, 70.f, h - 6.f, g_fSmall, Color(255, 120, 230, 160), StringAlignmentCenter);
    FillRR(Color(255, 66, 36, 40), sx, y + 3.f, 70.f, h - 6.f, 4.f);
    TxtAlign(L"Stop", sx, y + 3.f, 70.f, h - 6.f, g_fSmall, Color(255, 240, 130, 130), StringAlignmentCenter);
    return act;
}
static void UiSwatches(float x, float y) {
    int id = g_itemCounter++;
    const float h = 44.f;
    FillRR(C_ROW, x, y, CW, h, 6.f);
    FocusRing(id == g_sel, x, y, CW, h);
    Txt(L"Accent color", x + 14.f, y + 13.f, g_fReg, C_TXT);
    for (int i = 0; i < 6; ++i) {
        float sx = x + CW - 6.f * 34.f - 8.f + (float)i * 34.f, sy = y + 8.f;
        SolidBrush b(PALETTE[i]);
        g_gfx->FillEllipse(&b, sx, sy, 28.f, 28.f);
        if (g_themeIdx == i) {
            Pen p(C_WHITE, 2.f);
            g_gfx->DrawEllipse(&p, sx - 2.f, sy - 2.f, 32.f, 32.f);
        }
        if (g_mClick && Hit(sx, sy, 28.f, 28.f)) { g_themeIdx = i; g_sel = id; }
    }
    if (id == g_sel) {
        if (g_k.left) g_themeIdx = (g_themeIdx + 5) % 6;
        if (g_k.right) g_themeIdx = (g_themeIdx + 1) % 6;
    }
}
static void UiLogPanel(float x, float y, float w, float h) {
    FillRR(Color(255, 12, 13, 18), x, y, w, h, 6.f);
    StrokeRR(Color(255, 42, 46, 60), x, y, w, h, 6.f);
    g_gfx->SetClip(RectF(x + 2.f, y + 2.f, w - 4.f, h - 4.f));
    int lines = (int)((h - 8.f) / 16.f);
    int start = (std::max)(0, (int)g_luaLogs.size() - lines);
    float ly = y + 5.f;
    for (int i = start; i < (int)g_luaLogs.size(); ++i) {
        std::wstring ws = Widen(g_luaLogs[(size_t)i]);
        Txt(ws.c_str(), x + 8.f, ly, g_fMono, Color(255, 150, 225, 170));
        ly += 16.f;
    }
    g_gfx->ResetClip();
}
// ============================================================================
// MENU
// ============================================================================
static const wchar_t* TAB_NAMES[] = { L"Visuals", L"Aim Assist", L"Player", L"Lua", L"Settings" };
static const wchar_t* TAB_SUB[] = {
    L"ESP, skeleton and HUD options", L"Story-mode aim assist (hold the aim key)", L"Trainer toggles and live status",
    L"Lua 5.4 executor", L"Theme and application" };
static const int VK_CHOICES[] = { VK_RBUTTON, VK_LSHIFT, VK_LMENU, VK_XBUTTON1, VK_LCONTROL };
static const wchar_t* VK_NAMES[] = { L"Right Mouse", L"Left Shift", L"Left Alt", L"Mouse 4", L"Left Ctrl" };
static void TabVisuals(float cx, float cy) {
    const float gap = 28.f;
    const float colW = (CW - gap) * 0.5f;
    const float rightX = cx + colW + gap;
    Txt(L"ESP FEATURES", cx + 8.f, cy + 2.f, g_fSmall, C_DIM);
    Txt(L"SKELETON AND ADJUSTMENTS", rightX + 8.f, cy + 2.f, g_fSmall, C_DIM);
    GFill(ThemeColor(160), cx + 8.f, cy + 23.f, 42.f, 2.f);
    GFill(Color(255, 38, 41, 54), cx + 54.f, cy + 23.f, colW - 46.f, 1.f);
    GFill(ThemeColor(160), rightX + 8.f, cy + 23.f, 42.f, 2.f);
    GFill(Color(255, 38, 41, 54), rightX + 54.f, cy + 23.f, colW - 46.f, 1.f);
    float y = cy + 36.f;
    const float st = 40.f;
    UiToggle(cx, y, L"ESP master", g_cfg.esp, nullptr, colW); y += st;
    UiToggle(cx, y, L"2D boxes", g_cfg.boxes, nullptr, colW); y += st;
    UiToggle(cx, y, L"Corner style", g_cfg.cornerBox, nullptr, colW); y += st;
    UiToggle(cx, y, L"Box fill", g_cfg.boxFill, nullptr, colW); y += st;
    UiToggle(cx, y, L"Health and armor bars", g_cfg.bars, nullptr, colW); y += st;
    UiToggle(cx, y, L"Health percent", g_cfg.hpText, nullptr, colW); y += st;
    UiToggle(cx, y, L"Distance", g_cfg.dist, nullptr, colW); y += st;
    UiToggle(cx, y, L"Snaplines", g_cfg.snaplines, nullptr, colW); y += st;
    UiToggle(cx, y, L"Crosshair", g_cfg.crosshair, nullptr, colW); y += st;
    UiToggle(cx, y, L"Alt matrix layout", g_cfg.altMatrix, L"if boxes are misplaced", colW);
    float sy = cy + 38.f;
    UiSliderI(rightX, sy, L"Max distance", g_cfg.maxDist, 25, 500, L" m", colW); sy += 54.f;
    UiSliderI(rightX, sy, L"Line thickness", g_cfg.thickness, 1, 4, L" px", colW); sy += 54.f;
    UiToggle(rightX, sy, L"Skeleton", g_cfg.skeleton, nullptr, colW); sy += st;
    UiToggle(rightX, sy, L"Head dot", g_cfg.headDot, nullptr, colW); sy += st;
    UiToggle(rightX, sy, L"Fade with distance", g_cfg.distFade, nullptr, colW); sy += st;
    UiToggle(rightX, sy, L"Estimated skeleton only", g_cfg.skelEstimate, nullptr, colW); sy += st + 4.f;
    wchar_t b[128];
    swprintf_s(b, L"Skeleton source: %d game bones, %d estimated", g_status.skelReal, g_status.skelEst);
    Txt(b, rightX + 8.f, sy, g_fSmall, C_DIM);
    int combo = g_boneForce >= 0 ? g_boneForce : g_boneFound;
    if (g_demoMode) swprintf_s(b, L"Bone layout: n/a in demo mode");
    else if (combo < 0) swprintf_s(b, L"Bone layout: searching / not found");
    else swprintf_s(b, L"Bone layout: chain %d, layout %d, %ls space%ls", combo / 4, (combo >> 1) & 1,
        (combo & 1) ? L"local" : L"world", g_boneForce >= 0 ? L" (forced)" : L"");
    Txt(b, rightX + 8.f, sy + 16.f, g_fSmall, C_DIM);
}
static void TabAim(float cx, float cy) {
    float y = cy;
    UiToggle(cx, y, L"Enable aim assist", g_cfg.aimbot, L"F3"); y += 36;
    UiToggle(cx, y, L"Draw FOV circle", g_cfg.aimFovDraw); y += 42;
    UiSliderF(cx, y, L"FOV radius", g_cfg.aimFov, 30.f, 400.f, L"%.0f", L" px"); y += 50;
    UiSliderF(cx, y, L"Smoothing", g_cfg.aimSmooth, 1.f, 20.f, L"%.1f"); y += 50;
    UiSliderF(cx, y, L"Target height", g_cfg.aimHeight, -0.5f, 1.5f, L"%.2f", L" m"); y += 54;
    int ki = 0;
    for (int i = 0; i < 5; ++i) if (VK_CHOICES[i] == g_cfg.aimKey) ki = i;
    wchar_t buf[64];
    swprintf_s(buf, L"Aim key: %ls  (click to change)", VK_NAMES[ki]);
    if (UiButton(cx, y, 300.f, 32.f, buf)) g_cfg.aimKey = VK_CHOICES[(ki + 1) % 5];
    y += 46;
    FillRR(C_CARD, cx, y, CW, 74.f, 8.f);
    Txt(L"Moves the mouse toward the NPC nearest your crosshair.", cx + 14.f, y + 10.f, g_fSmall, C_DIM);
    Txt(L"Live story mode only. Disabled in demo mode and when BattlEye is running.", cx + 14.f, y + 30.f, g_fSmall, C_DIM);
    Txt(L"Uses the world-to-screen matrix, so it needs no extra offsets.", cx + 14.f, y + 50.f, g_fSmall, C_DIM);
}
static void TabPlayer(float cx, float cy) {
    float y = cy;
    UiToggle(cx, y, L"God mode", g_cfg.godmode, L"F1"); y += 36;
    UiToggle(cx, y, L"Infinite stamina", g_cfg.stamina); y += 36;
    UiToggle(cx, y, L"Auto vehicle repair", g_cfg.vehRepair, L"F2"); y += 48;
    FillRR(C_CARD, cx, y, CW, 190.f, 8.f);
    Txt(L"LOCAL PLAYER", cx + 16.f, y + 12.f, g_fBold, ThemeColor());
    UiBar(cx + 16.f, y + 42.f, CW - 32.f, L"Health", g_status.hp, g_status.maxHp, Color(255, 60, 200, 110));
    UiBar(cx + 16.f, y + 86.f, CW - 32.f, L"Armor", g_status.armor, 100.f, Color(255, 59, 130, 246));
    wchar_t buf[128];
    swprintf_s(buf, L"Vehicle: %ls   body/engine HP: %.0f / %.0f", g_status.inVehicle ? L"yes" : L"none",
        g_status.vehHp, g_status.vehEngHp);
    Txt(buf, cx + 16.f, y + 134.f, g_fSmall, C_DIM);
    swprintf_s(buf, L"Peds drawn: %d     Mode: %ls", g_status.pedCount, g_demoMode ? L"DEMO" : L"LIVE");
    Txt(buf, cx + 16.f, y + 156.f, g_fSmall, C_DIM);
}
static void TabLua(float cx, float cy) {
    float y = cy;
    if (UiButton(cx, y, 124.f, 32.f, L"Run clipboard")) ExecClipboard();
    if (UiButton(cx + 132.f, y, 124.f, 32.f, L"Reload list")) { ScanScripts(); LogLua("rescanned scripts"); }
    if (UiButton(cx + 264.f, y, 124.f, 32.f, L"Stop all")) { StopAllScripts(); LogLua("all scripts stopped"); }
    if (UiButton(cx + 396.f, y, 124.f, 32.f, L"Clear log")) g_luaLogs.clear();
    y += 44;
    const int vis = 5;
    int n = (int)g_scripts.size();
    g_scriptScroll = ClampI(g_scriptScroll, 0, (std::max)(0, n - vis));
    if (g_wheel != 0 && Hit(cx, y, CW, vis * 30.f)) {
        g_scriptScroll = ClampI(g_scriptScroll - (g_wheel > 0 ? 1 : -1), 0, (std::max)(0, n - vis));
    }
    int fi = g_sel - g_itemCounter;           // focused script index
    if ((g_k.up || g_k.down) && fi >= 0 && fi < n) {
        if (fi < g_scriptScroll) g_scriptScroll = fi;
        if (fi >= g_scriptScroll + vis) g_scriptScroll = fi - vis + 1;
    }
    FillRR(C_CARD, cx, y - 4.f, CW, vis * 30.f + 8.f, 8.f);
    int baseId = g_itemCounter;
    for (int i = 0; i < n; ++i) {
        bool visible = i >= g_scriptScroll && i < g_scriptScroll + vis;
        if (!visible) { ++g_itemCounter; continue; }
        float ry = y + (float)(i - g_scriptScroll) * 30.f;
        bool active = ScriptActive(g_scripts[(size_t)i].sid);
        int act = UiScriptRow(cx + 4.f, ry, CW - 8.f, g_scripts[(size_t)i], active);
        if (act == 1) RunListScript((size_t)i);
        else if (act == 2) StopListScript((size_t)i);
    }
    (void)baseId;
    if (n == 0) Txt(L"No .lua files in the scripts folder.", cx + 14.f, y + 8.f, g_fReg, C_DIM);
    y += vis * 30.f + 14.f;
    Txt(L"OUTPUT   (console window also accepts Lua and :help)", cx, y, g_fSmall, C_DIM);
    UiLogPanel(cx, y + 20.f, CW, 176.f);
}
static void TabSettings(float cx, float cy) {
    float y = cy;
    UiToggle(cx, y, L"Watermark", g_cfg.watermark); y += 36;
    UiSwatches(cx, y); y += 56;
    FillRR(C_CARD, cx, y, CW, 118.f, 8.f);
    Txt(L"ABOUT", cx + 16.f, y + 12.f, g_fBold, ThemeColor());
    wchar_t buf[160];
    if (g_game->build)
        swprintf_s(buf, L"NightmareProject - %ls - build %d expected", g_game->name, g_game->build);
    else
        swprintf_s(buf, L"NightmareProject - %ls", g_game->name);
    Txt(buf, cx + 16.f, y + 38.f, g_fSmall, C_DIM);
    std::wstring lv = Widen(LUA_RELEASE);
    swprintf_s(buf, L"Scripting: %ls (sandboxed)   Attached build: %d", lv.c_str(), g_build);
    Txt(buf, cx + 16.f, y + 58.f, g_fSmall, C_DIM);
    Txt(L"Keys: INSERT menu | UP/DOWN select | LEFT/RIGHT adjust | ENTER use | Q/E tabs", cx + 16.f, y + 78.f, g_fSmall, C_DIM);
    Txt(L"F1 god | F2 repair | F3 aim | F4 run clipboard | END exit", cx + 16.f, y + 96.f, g_fSmall, C_DIM);
    y += 134;
    if (UiButton(cx, y, 160.f, 34.f, L"Change game")) { g_changeGame = true; g_running = false; }
    if (UiButton(cx + 172.f, y, 160.f, 34.f, L"Exit")) g_running = false;
}
static void DrawNavIcon(int tab, float x, float y, bool active) {
    Color c = active ? ThemeColor() : C_DIM;
    Pen p(c, 1.6f);
    switch (tab) {
    case 0: // Visuals: framed box
        g_gfx->DrawRectangle(&p, x + 3.f, y + 3.f, 14.f, 14.f);
        g_gfx->DrawLine(&p, x + 3.f, y + 7.f, x + 7.f, y + 7.f);
        g_gfx->DrawLine(&p, x + 13.f, y + 3.f, x + 17.f, y + 3.f);
        g_gfx->DrawLine(&p, x + 17.f, y + 13.f, x + 17.f, y + 17.f);
        break;
    case 1: // Aim: reticle
        g_gfx->DrawEllipse(&p, x + 3.f, y + 3.f, 14.f, 14.f);
        g_gfx->DrawLine(&p, x + 10.f, y + 1.f, x + 10.f, y + 7.f);
        g_gfx->DrawLine(&p, x + 10.f, y + 13.f, x + 10.f, y + 19.f);
        g_gfx->DrawLine(&p, x + 1.f, y + 10.f, x + 7.f, y + 10.f);
        g_gfx->DrawLine(&p, x + 13.f, y + 10.f, x + 19.f, y + 10.f);
        break;
    case 2: // Player: head and shoulders
        g_gfx->DrawEllipse(&p, x + 6.f, y + 2.f, 8.f, 8.f);
        g_gfx->DrawArc(&p, x + 3.f, y + 9.f, 14.f, 13.f, 200.f, 140.f);
        break;
    case 3: // Lua: angle brackets and slash
        g_gfx->DrawLine(&p, x + 7.f, y + 4.f, x + 3.f, y + 10.f);
        g_gfx->DrawLine(&p, x + 3.f, y + 10.f, x + 7.f, y + 16.f);
        g_gfx->DrawLine(&p, x + 13.f, y + 4.f, x + 17.f, y + 10.f);
        g_gfx->DrawLine(&p, x + 17.f, y + 10.f, x + 13.f, y + 16.f);
        g_gfx->DrawLine(&p, x + 12.f, y + 3.f, x + 8.f, y + 17.f);
        break;
    case 4: // Settings: simple gear-like mark
        g_gfx->DrawEllipse(&p, x + 6.f, y + 6.f, 8.f, 8.f);
        g_gfx->DrawEllipse(&p, x + 9.f, y + 9.f, 2.f, 2.f);
        g_gfx->DrawLine(&p, x + 10.f, y + 1.f, x + 10.f, y + 5.f);
        g_gfx->DrawLine(&p, x + 10.f, y + 15.f, x + 10.f, y + 19.f);
        g_gfx->DrawLine(&p, x + 1.f, y + 10.f, x + 5.f, y + 10.f);
        g_gfx->DrawLine(&p, x + 15.f, y + 10.f, x + 19.f, y + 10.f);
        break;
    }
}
static void DrawBrandMark(float x, float y, float size) {
    GraphicsPath badgePath;
    RRPath(badgePath, x, y, size, size, size * 0.24f);
    LinearGradientBrush badgeBrush(PointF(x, y), PointF(x + size, y + size),
        Color(255, 25, 28, 42), Color(255, 36, 28, 54));
    g_gfx->FillPath(&badgeBrush, &badgePath);
    StrokeRR(ThemeColor(115), x, y, size, size, size * 0.24f, 1.f);
    PointF markPts[] = {
        PointF(x + size * 0.22f, y + size * 0.18f),
        PointF(x + size * 0.40f, y + size * 0.18f),
        PointF(x + size * 0.68f, y + size * 0.58f),
        PointF(x + size * 0.68f, y + size * 0.18f),
        PointF(x + size * 0.82f, y + size * 0.18f),
        PointF(x + size * 0.82f, y + size * 0.82f),
        PointF(x + size * 0.63f, y + size * 0.82f),
        PointF(x + size * 0.34f, y + size * 0.42f),
        PointF(x + size * 0.34f, y + size * 0.82f),
        PointF(x + size * 0.22f, y + size * 0.82f)
    };
    PointF shadowPts[sizeof(markPts) / sizeof(markPts[0])];
    for (size_t i = 0; i < sizeof(markPts) / sizeof(markPts[0]); ++i)
        shadowPts[i] = PointF(markPts[i].X + 1.f, markPts[i].Y + 1.5f);
    GraphicsPath shadowPath;
    shadowPath.AddPolygon(shadowPts, (INT)(sizeof(shadowPts) / sizeof(shadowPts[0])));
    SolidBrush markShadow(Color(130, 0, 0, 0));
    g_gfx->FillPath(&markShadow, &shadowPath);
    GraphicsPath markPath;
    markPath.AddPolygon(markPts, (INT)(sizeof(markPts) / sizeof(markPts[0])));
    LinearGradientBrush markBrush(PointF(x + size * 0.20f, y + size * 0.18f),
        PointF(x + size * 0.82f, y + size * 0.82f),
        Color(255, 85, 145, 255), Color(255, 185, 91, 255));
    g_gfx->FillPath(&markBrush, &markPath);
    Pen markEdge(Color(95, 255, 255, 255), 0.7f);
    g_gfx->DrawPath(&markEdge, &markPath);
}
static void DrawMenu() {
    if (!g_menuOpen) return;
    float PW = (std::max)(900.f, (std::min)(1120.f, (float)g_sw - 32.f));
    float PH = (std::max)(620.f, (std::min)(740.f, (float)g_sh - 32.f));
    float SB = ClampF(PW * 0.22f, 210.f, 248.f);
    const float TOP = 34.f;
    const float HD = 104.f;
    CW = PW - SB - 56.f;
    if (g_mClick && Hit((float)g_menuX + PW - 42.f, (float)g_menuY + 3.f, 32.f, 28.f)) {
        g_menuOpen = false;
        g_dragging = false;
        return;
    }
    // Drag by the title/header area.
    if (g_mClick && Hit((float)g_menuX, (float)g_menuY, PW, HD)) {
        g_dragging = true;
        g_dragOff.x = g_mouse.x - g_menuX;
        g_dragOff.y = g_mouse.y - g_menuY;
    }
    if (!g_mDown) g_dragging = false;
    if (g_dragging) {
        g_menuX = g_mouse.x - g_dragOff.x;
        g_menuY = g_mouse.y - g_dragOff.y;
    }
    g_menuX = ClampI(g_menuX, 0, (std::max)(0, g_sw - (int)PW));
    g_menuY = ClampI(g_menuY, 0, (std::max)(0, g_sh - (int)PH));
    const float px = (float)g_menuX;
    const float py = (float)g_menuY;
    // Window surface, chrome, and sidebar.
    FillRR(Color(78, 0, 0, 0), px - 6.f, py + 8.f, PW + 12.f, PH + 12.f, 16.f);
    FillRR(Color(248, 14, 15, 22), px, py, PW, PH, 14.f);
    FillRR(Color(255, 10, 11, 16), px, py + TOP, SB, PH - TOP, 14.f);
    GFill(Color(255, 10, 11, 16), px + SB - 12.f, py + TOP, 12.f, PH - TOP);
    FillRR(Color(255, 18, 19, 27), px, py, PW, TOP, 14.f);
    GFill(Color(255, 18, 19, 27), px, py + 20.f, PW, TOP - 20.f);
    StrokeRR(ThemeColor(95), px, py, PW, PH, 14.f, 1.f);
    wchar_t titleBar[96];
    swprintf_s(titleBar, L"NIGHTMARE PROJECT  /  %ls", g_game->shortName);
    Txt(titleBar, px + 18.f, py + 10.f, g_fSmall, C_DIM);
    Pen chromePen(Color(255, 132, 137, 153), 1.3f);
    float closeX = px + PW - 28.f;
    g_gfx->DrawLine(&chromePen, closeX - 5.f, py + 10.f, closeX + 5.f, py + 20.f);
    g_gfx->DrawLine(&chromePen, closeX + 5.f, py + 10.f, closeX - 5.f, py + 20.f);
    DrawBrandMark(px + 17.f, py + 48.f, 44.f);
    Txt(L"NIGHTMARE", px + 70.f, py + 56.f, g_fBold, C_WHITE);
    Txt(L"P R O J E C T", px + 71.f, py + 79.f, g_fSmall, C_DIM);
    GFill(Color(255, 35, 38, 50), px + 16.f, py + 100.f, SB - 32.f, 1.f);
    GFill(Color(255, 37, 40, 53), px + SB, py + HD, PW - SB, 1.f);
    // Sidebar navigation.
    const int activeScripts = ActiveScriptCount();
    for (int i = 0; i < 5; ++i) {
        float tx = px + 14.f;
        float ty = py + 116.f + (float)i * 54.f;
        float tw = SB - 28.f;
        const float th = 46.f;
        bool hov = Hit(tx, ty, tw, th);
        if (hov && g_mClick) {
            g_tab = i;
            g_sel = 0;
            g_activeSlider = -1;
        }
        bool selected = (g_tab == i);
        if (selected) {
            FillRR(ThemeColor(34), tx, ty, tw, th, 8.f);
            FillRR(ThemeColor(), tx, ty + 10.f, 3.f, th - 20.f, 2.f);
        }
        else if (hov) {
            FillRR(Color(255, 20, 22, 30), tx, ty, tw, th, 8.f);
        }
        DrawNavIcon(i, tx + 14.f, ty + 13.f, selected);
        float labelW = (i == 3 && activeScripts > 0) ? tw - 86.f : tw - 56.f;
        TxtAlign(TAB_NAMES[i], tx + 46.f, ty, labelW, th, g_fBold,
            selected ? C_WHITE : C_DIM, StringAlignmentNear);
        if (i == 3 && activeScripts > 0) {
            wchar_t b[8];
            swprintf_s(b, L"%d", activeScripts);
            FillRR(ThemeColor(), tx + tw - 32.f, ty + 14.f, 22.f, 18.f, 9.f);
            TxtAlign(b, tx + tw - 32.f, ty + 14.f, 22.f, 18.f, g_fSmall,
                C_WHITE, StringAlignmentCenter);
        }
    }
    // Compact session card.
    float sy = py + PH - 88.f;
    FillRR(C_CARD, px + 14.f, sy, SB - 28.f, 68.f, 8.f);
    SolidBrush modeDot(g_demoMode ? Color(255, 245, 170, 40) : Color(255, 34, 197, 94));
    g_gfx->FillEllipse(&modeDot, px + 28.f, sy + 16.f, 8.f, 8.f);
    TxtAlign(g_demoMode ? L"DEMO DATA" : g_game->shortName, px + 43.f, sy + 6.f, SB - 70.f, 22.f,
        g_fBold, C_TXT, StringAlignmentNear);
    wchar_t sideInfo[64];
    swprintf_s(sideInfo, L"Peds: %d   |   Lua: %d", g_status.pedCount, activeScripts);
    Txt(sideInfo, px + 28.f, sy + 39.f, g_fSmall, C_DIM);
    // Page title and mode badge.
    Txt(TAB_NAMES[g_tab], px + SB + 28.f, py + 43.f, g_fTitle, C_WHITE);
    TxtAlign(TAB_SUB[g_tab], px + SB + 29.f, py + 75.f,
        PW - SB - 220.f, 20.f, g_fSmall, C_DIM, StringAlignmentNear);
    wchar_t modeText[32];
    if (g_demoMode) swprintf_s(modeText, L"DEMO MODE");
    else swprintf_s(modeText, L"LIVE  /  %d", g_build);
    Color modeColor = g_demoMode ? ThemeColor() : Color(255, 34, 197, 94);
    float bx = px + PW - 174.f;
    float by = py + 55.f;
    FillRR(Color(42, modeColor.GetR(), modeColor.GetG(), modeColor.GetB()), bx, by, 150.f, 30.f, 15.f);
    StrokeRR(modeColor, bx, by, 150.f, 30.f, 15.f, 1.f);
    SolidBrush badgeDot(modeColor);
    g_gfx->FillEllipse(&badgeDot, bx + 12.f, by + 11.f, 8.f, 8.f);
    TxtAlign(modeText, bx + 24.f, by, 116.f, 30.f, g_fBold, modeColor, StringAlignmentCenter);
    // Keyboard hints.
    float footerY = py + PH - 32.f;
    GFill(Color(255, 37, 40, 53), px + SB + 1.f, footerY - 8.f, PW - SB - 2.f, 1.f);
    TxtAlign(L"INSERT  hide/show     Q / E  tabs     UP / DOWN  select",
        px + SB + 24.f, footerY, PW - SB - 160.f, 18.f, g_fSmall, C_DIM, StringAlignmentNear);
    TxtAlign(L"END  exit", px + PW - 112.f, footerY, 88.f, 18.f,
        g_fSmall, C_DIM, StringAlignmentFar);
    // Page content.
    g_itemCounter = 0;
    float cx = px + SB + 28.f;
    float cy = py + HD + 18.f;
    switch (g_tab) {
    case 0: TabVisuals(cx, cy); break;
    case 1: TabAim(cx, cy); break;
    case 2: TabPlayer(cx, cy); break;
    case 3: TabLua(cx, cy); break;
    default: TabSettings(cx, cy); break;
    }
    g_itemCount = (std::max)(1, g_itemCounter);
    g_sel = ClampI(g_sel, 0, g_itemCount - 1);
}
// ============================================================================
// OVERLAY WINDOW
// ============================================================================
static LRESULT CALLBACK OverlayProc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
    case WM_MOUSEWHEEL: g_wheel += GET_WHEEL_DELTA_WPARAM(w); return 0;
    case WM_MOUSEACTIVATE: return MA_NOACTIVATE;
    case WM_ERASEBKGND: return 1;
    }
    return DefWindowProcW(h, m, w, l);
}
static bool CreateOverlay() {
    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(wc);
    wc.lpfnWndProc = OverlayProc;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
    wc.lpszClassName = L"NightmareProjectOverlay";
    if (!RegisterClassExW(&wc) && GetLastError() != ERROR_CLASS_ALREADY_EXISTS) return false;
    g_overlayWnd = CreateWindowExW(
        WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW,
        wc.lpszClassName, L"NightmareProject", WS_POPUP, 0, 0, 64, 64,
        nullptr, nullptr, wc.hInstance, nullptr);
    return g_overlayWnd != nullptr;
}
static void SetClickThrough(bool through) {
    LONG_PTR ex = GetWindowLongPtrW(g_overlayWnd, GWL_EXSTYLE);
    LONG_PTR want = through ? (ex | WS_EX_TRANSPARENT) : (ex & ~(LONG_PTR)WS_EX_TRANSPARENT);
    if (want != ex) {
        SetWindowLongPtrW(g_overlayWnd, GWL_EXSTYLE, want);
        SetWindowPos(g_overlayWnd, HWND_TOPMOST, 0, 0, 0, 0,
            SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_FRAMECHANGED);
    }
}
// Where should the overlay be? Returns false if it should be hidden.
static bool ComputeOverlayRect(int& x, int& y, int& w, int& h) {
    if (g_demoMode) {
        x = 0; y = 0; w = GetSystemMetrics(SM_CXSCREEN); h = GetSystemMetrics(SM_CYSCREEN);
        return true;
    }
    if (!g_gameWnd || !IsWindow(g_gameWnd)) g_gameWnd = FindWindowW(g_game->wndClass, nullptr);
    if (!g_gameWnd || IsIconic(g_gameWnd)) return false;
    RECT rc; POINT o{ 0, 0 };
    if (!GetClientRect(g_gameWnd, &rc)) return false;
    ClientToScreen(g_gameWnd, &o);
    x = o.x; y = o.y; w = rc.right - rc.left; h = rc.bottom - rc.top;
    return w >= 64 && h >= 64;
}
static void Present(Canvas& c, int x, int y) {
    c.gr->Flush();
    POINT dst{ x, y }, src{ 0, 0 };
    SIZE sz{ c.w, c.h };
    BLENDFUNCTION bf{ AC_SRC_OVER, 0, 255, AC_SRC_ALPHA };
    HDC scr = GetDC(nullptr);
    UpdateLayeredWindow(g_overlayWnd, scr, &dst, &sz, c.mem, &src, 0, &bf, ULW_ALPHA);
    ReleaseDC(nullptr, scr);
}
// ============================================================================
// GAME SELECTION WINDOW (launcher)
//   Returns the index into kGames, or -1 if the user closed it.
// ============================================================================
struct LauncherState {
    POINT mouse{ -1, -1 };
    bool click = false, dbl = false, enter = false, esc = false;
    bool launch = false, quit = false;
    int sel = 0;
};
static LauncherState g_ls;
static int g_lw = 640, g_lh = 420;
static LRESULT CALLBACK LauncherProc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
    case WM_NCHITTEST: {
        POINT p; p.x = (short)LOWORD(l); p.y = (short)HIWORD(l);
        ScreenToClient(h, &p);
        if (p.y >= 0 && p.y < 36 && p.x < g_lw - 48) return HTCAPTION;   // drag by title bar
        return HTCLIENT;
    }
    case WM_MOUSEMOVE:
        g_ls.mouse.x = (short)LOWORD(l); g_ls.mouse.y = (short)HIWORD(l);
        return 0;
    case WM_LBUTTONDOWN:
        g_ls.mouse.x = (short)LOWORD(l); g_ls.mouse.y = (short)HIWORD(l);
        g_ls.click = true;
        return 0;
    case WM_LBUTTONDBLCLK:
        g_ls.mouse.x = (short)LOWORD(l); g_ls.mouse.y = (short)HIWORD(l);
        g_ls.click = true; g_ls.dbl = true;
        return 0;
    case WM_KEYDOWN:
        if (w == VK_UP)          g_ls.sel = (g_ls.sel + kGameCount - 1) % kGameCount;
        else if (w == VK_DOWN)   g_ls.sel = (g_ls.sel + 1) % kGameCount;
        else if (w == VK_RETURN) g_ls.enter = true;
        else if (w == VK_ESCAPE) g_ls.esc = true;
        return 0;
    case WM_CLOSE: g_ls.quit = true; return 0;
    case WM_ERASEBKGND: return 1;
    }
    return DefWindowProcW(h, m, w, l);
}
static int RunLauncher() {
    FontFamily famUi(L"Segoe UI");
    const FontFamily* fu = famUi.IsAvailable() ? &famUi : FontFamily::GenericSansSerif();
    Font fReg(fu, 14.f, FontStyleRegular, UnitPixel);
    Font fBold(fu, 14.f, FontStyleBold, UnitPixel);
    Font fTitle(fu, 22.f, FontStyleBold, UnitPixel);
    Font fSmall(fu, 12.f, FontStyleRegular, UnitPixel);
    Font fIcon(fu, 20.f, FontStyleBold, UnitPixel);
    g_lw = 640;
    g_lh = (std::max)(380, 140 + kGameCount * 96 + 90);
    g_ls = LauncherState();
    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(wc);
    wc.style = CS_DBLCLKS;
    wc.lpfnWndProc = LauncherProc;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
    wc.lpszClassName = L"NightmareLauncher";
    if (!RegisterClassExW(&wc) && GetLastError() != ERROR_CLASS_ALREADY_EXISTS) return -1;
    int scrW = GetSystemMetrics(SM_CXSCREEN), scrH = GetSystemMetrics(SM_CYSCREEN);
    HWND hw = CreateWindowExW(WS_EX_APPWINDOW, wc.lpszClassName, L"NightmareProject - Select game",
        WS_POPUP, (scrW - g_lw) / 2, (scrH - g_lh) / 2, g_lw, g_lh, nullptr, nullptr, wc.hInstance, nullptr);
    if (!hw) { UnregisterClassW(wc.lpszClassName, wc.hInstance); return -1; }
    ShowWindow(hw, SW_SHOW);
    SetForegroundWindow(hw);
    SetFocus(hw);
    Canvas cv;
    if (!cv.Create(g_lw, g_lh)) {
        DestroyWindow(hw); UnregisterClassW(wc.lpszClassName, wc.hInstance); return -1;
    }
    bool running[16] = {};
    bool be = false;
    ULONGLONG lastStatus = 0;
    const float cardX = 28.f, cardY0 = 140.f, cardW = (float)g_lw - 56.f, cardH = 84.f, cardStep = 96.f;
    const float btnY = (float)g_lh - 62.f;
    const float launchX = (float)g_lw - 28.f - 170.f, exitX = launchX - 12.f - 110.f;
    auto inRect = [&](float x, float y, float w, float h) {
        return g_ls.mouse.x >= x && g_ls.mouse.x < x + w && g_ls.mouse.y >= y && g_ls.mouse.y < y + h;
        };
    while (!g_ls.launch && !g_ls.quit) {
        MSG msg;
        while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        ULONGLONG now = GetTickCount64();
        if (now - lastStatus > 1000 || lastStatus == 0) {
            lastStatus = now;
            be = IsBattlEyeRunning();
            for (int i = 0; i < kGameCount && i < 16; ++i)
                running[i] = !kGames[i].demo && FindProcId(kGames[i].exe) != 0;
        }
        // ---- input ----
        if (g_ls.click) {
            if (inRect((float)g_lw - 48.f, 0.f, 48.f, 36.f)) g_ls.quit = true;
            for (int i = 0; i < kGameCount; ++i)
                if (inRect(cardX, cardY0 + i * cardStep, cardW, cardH)) {
                    g_ls.sel = i;
                    if (g_ls.dbl) g_ls.launch = true;
                }
            if (inRect(launchX, btnY, 170.f, 40.f)) g_ls.launch = true;
            if (inRect(exitX, btnY, 110.f, 40.f)) g_ls.quit = true;
        }
        if (g_ls.enter) g_ls.launch = true;
        if (g_ls.esc) g_ls.quit = true;
        g_ls.click = g_ls.dbl = g_ls.enter = g_ls.esc = false;
        // ---- draw ----
        g_gfx = cv.gr;
        g_gfx->Clear(Color(255, 14, 15, 22));
        GFill(Color(255, 18, 19, 27), 0.f, 0.f, (float)g_lw, 36.f);
        Txt(L"NIGHTMARE PROJECT  /  GAME SELECT", 16.f, 10.f, &fSmall, C_DIM);
        {
            Pen xp(inRect((float)g_lw - 48.f, 0.f, 48.f, 36.f) ? Color(255, 239, 68, 68) : Color(255, 132, 137, 153), 1.3f);
            float xx = (float)g_lw - 28.f;
            g_gfx->DrawLine(&xp, xx - 5.f, 12.f, xx + 5.f, 22.f);
            g_gfx->DrawLine(&xp, xx + 5.f, 12.f, xx - 5.f, 22.f);
        }
        DrawBrandMark(28.f, 56.f, 52.f);
        Txt(L"Select a game", 96.f, 54.f, &fTitle, C_WHITE);
        Txt(L"Choose which game the overlay should attach to.", 97.f, 86.f, &fSmall, C_DIM);
        GFill(Color(255, 37, 40, 53), 28.f, 122.f, cardW, 1.f);
        for (int i = 0; i < kGameCount; ++i) {
            const GameProfile& gp = kGames[i];
            float x = cardX, y = cardY0 + i * cardStep;
            bool sel = (g_ls.sel == i), hov = inRect(x, y, cardW, cardH);
            FillRR(sel ? ThemeColor(28) : (hov ? C_ROWH : C_ROW), x, y, cardW, cardH, 10.f);
            StrokeRR(sel ? ThemeColor(230) : Color(255, 38, 41, 54), x, y, cardW, cardH, 10.f, sel ? 1.5f : 1.f);
            FillRR(ThemeColor(sel ? 70 : 40), x + 16.f, y + 18.f, 48.f, 48.f, 12.f);
            TxtAlign(gp.icon, x + 16.f, y + 18.f, 48.f, 48.f, &fIcon, sel ? C_WHITE : C_TXT, StringAlignmentCenter);
            Txt(gp.name, x + 80.f, y + 14.f, &fBold, C_WHITE);
            TxtAlign(gp.subtitle, x + 80.f, y + 36.f, cardW - 80.f - 170.f, 18.f, &fSmall, C_DIM, StringAlignmentNear);
            const wchar_t* badge; const wchar_t* detail; Color bc;
            if (gp.demo) {
                badge = L"AVAILABLE"; bc = ThemeColor(); detail = L"Always available - nothing is attached";
            }
            else if (be) {
                badge = L"BATTLEYE"; bc = Color(255, 239, 68, 68); detail = L"BattlEye detected - live mode is refused, demo is used";
            }
            else if (running[i]) {
                badge = L"RUNNING"; bc = Color(255, 34, 197, 94); detail = L"Process detected - will attach";
            }
            else {
                badge = L"NOT RUNNING"; bc = Color(255, 245, 170, 40); detail = L"Not detected - demo until the game starts, then auto-attaches";
            }
            TxtAlign(detail, x + 80.f, y + 56.f, cardW - 80.f - 20.f, 18.f, &fSmall,
                Color(255, 110, 116, 134), StringAlignmentNear);
            float bx = x + cardW - 146.f, by = y + 14.f;
            FillRR(Color(42, bc.GetR(), bc.GetG(), bc.GetB()), bx, by, 130.f, 24.f, 12.f);
            StrokeRR(bc, bx, by, 130.f, 24.f, 12.f, 1.f);
            SolidBrush dot(bc);
            g_gfx->FillEllipse(&dot, bx + 12.f, by + 8.f, 8.f, 8.f);
            TxtAlign(badge, bx + 22.f, by, 104.f, 24.f, &fSmall, bc, StringAlignmentCenter);
        }
        // footer
        GFill(Color(255, 37, 40, 53), 28.f, (float)g_lh - 74.f, cardW, 1.f);
        TxtAlign(L"UP / DOWN  select     ENTER  launch     ESC  exit", 28.f, btnY, exitX - 40.f, 40.f,
            &fSmall, C_DIM, StringAlignmentNear);
        {
            bool hE = inRect(exitX, btnY, 110.f, 40.f), hL = inRect(launchX, btnY, 170.f, 40.f);
            FillRR(hE ? Color(255, 48, 54, 72) : Color(255, 34, 37, 50), exitX, btnY, 110.f, 40.f, 8.f);
            StrokeRR(Color(255, 60, 64, 82), exitX, btnY, 110.f, 40.f, 8.f, 1.f);
            TxtAlign(L"Exit", exitX, btnY, 110.f, 40.f, &fReg, C_WHITE, StringAlignmentCenter);
            FillRR(ThemeColor(hL ? 255 : 210), launchX, btnY, 170.f, 40.f, 8.f);
            TxtAlign(L"Launch", launchX, btnY, 170.f, 40.f, &fBold, C_WHITE, StringAlignmentCenter);
        }
        GStroke(ThemeColor(95), 0.f, 0.f, (float)g_lw - 1.f, (float)g_lh - 1.f, 1.f);
        g_gfx->Flush();
        g_gfx = nullptr;
        HDC wdc = GetDC(hw);
        BitBlt(wdc, 0, 0, g_lw, g_lh, cv.mem, 0, 0, SRCCOPY);
        ReleaseDC(hw, wdc);
        Sleep(10);
    }
    int result = g_ls.launch ? g_ls.sel : -1;
    cv.Destroy();
    DestroyWindow(hw);
    UnregisterClassW(wc.lpszClassName, wc.hInstance);
    return result;
}
// ============================================================================
// MAIN LOOP (runs for the game chosen in the launcher)
// ============================================================================
static void RunApp() {
    // fonts live only inside this function (destroyed before GdiplusShutdown)
    FontFamily famUi(L"Segoe UI");
    FontFamily famMono(L"Consolas");
    const FontFamily* fu = famUi.IsAvailable() ? &famUi : FontFamily::GenericSansSerif();
    const FontFamily* fm = famMono.IsAvailable() ? &famMono : FontFamily::GenericMonospace();
    Font fReg(fu, 14.f, FontStyleRegular, UnitPixel);
    Font fBold(fu, 14.f, FontStyleBold, UnitPixel);
    Font fTitle(fu, 22.f, FontStyleBold, UnitPixel);
    Font fSmall(fu, 12.f, FontStyleRegular, UnitPixel);
    Font fMono(fm, 12.f, FontStyleRegular, UnitPixel);
    g_fReg = &fReg; g_fBold = &fBold; g_fTitle = &fTitle; g_fSmall = &fSmall; g_fMono = &fMono;
    // reset per-run state (RunApp can run again after "Change game")
    g_running = true;
    g_menuOpen = true;
    g_tab = 0; g_sel = 0;
    g_demoMode = true;
    g_forceDemo = g_game->demo;
    g_hProcess = nullptr; g_base = 0; g_pid = 0; g_build = 0;
    g_localPed = 0; g_matrixOk = false; g_gameWnd = nullptr;
    g_peds.clear();
    g_boneFound = -1; g_boneForce = -1; g_boneFailStreak = 0;
    g_scripts.clear();
    g_luaLogs.clear();
    Canvas canvas;
    if (!CreateOverlay()) { std::printf("[!] Could not create the overlay window.\n"); return; }
    wchar_t exe[MAX_PATH] = { 0 };
    GetModuleFileNameW(nullptr, exe, MAX_PATH);
    g_scriptsDir = fs::path(exe).parent_path() / "scripts";
    InitLua();
    ScanScripts();
    static bool consoleStarted = false;
    if (!consoleStarted) { consoleStarted = true; std::thread(ConsoleThread).detach(); }
    // initial attach
    if (!g_forceDemo) {
        if (IsBattlEyeRunning()) std::printf("[!] BattlEye detected: live mode refused, using DEMO.\n");
        else if (!TryAttach()) std::printf("[i] %ls not found: DEMO mode (will auto-attach if it starts).\n", g_game->exe);
    }
    else std::printf("[i] %ls: demo mode (no process attached).\n", g_game->name);
    std::printf("Keys: INSERT menu | END exit | F1 god | F2 repair | F3 aim | F4 run clipboard\n");
    std::printf("Console: type Lua or :help   (skeleton tuning: game.bone_dump(), game.bone_slot(bone, slot))\n");
    ULONGLONG lastTick = GetTickCount64(), lastCheck = 0, lastLive = 0;
    float simTime = 0.f, fps = 60.f;
    bool shown = false;
    int lastSw = 0, lastSh = 0;
    while (g_running) {
        MSG msg;
        while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        ULONGLONG now = GetTickCount64();
        float dt = (float)(now - lastTick) / 1000.f;
        lastTick = now;
        if (dt > 0.f && dt < 1.f) fps = fps * 0.95f + (1.f / dt) * 0.05f;
        simTime += dt;
        // --- periodic housekeeping: attach / detach ---
        if (now - lastCheck > 1500) {
            lastCheck = now;
            if (!g_demoMode) {
                if (g_hProcess && WaitForSingleObject(g_hProcess, 0) == WAIT_OBJECT_0) DetachGame("game closed");
                else if (IsBattlEyeRunning()) DetachGame("BattlEye started");
            }
            else if (!g_forceDemo) {
                TryAttach();
            }
        }
        // --- overlay placement / visibility ---
        int ox = 0, oy = 0, ow = 0, oh = 0;
        bool want = ComputeOverlayRect(ox, oy, ow, oh);
        HWND fg = GetForegroundWindow();
        g_gameFocused = g_demoMode || fg == g_gameWnd || fg == g_overlayWnd;
        bool visible = want && g_gameFocused;
        if (visible != shown) {
            ShowWindow(g_overlayWnd, visible ? SW_SHOWNOACTIVATE : SW_HIDE);
            shown = visible;
        }
        if (want) {
            g_ox = ox; g_oy = oy; g_sw = ow; g_sh = oh;
            if (ow != lastSw || oh != lastSh || !canvas.gr) {
                if (canvas.Create(ow, oh)) { lastSw = ow; lastSh = oh; }
            }
        }
        // --- input ---
        bool kIns = KeyPressed(VK_INSERT), kEnd = KeyPressed(VK_END);
        bool kF1 = KeyPressed(VK_F1), kF2 = KeyPressed(VK_F2), kF3 = KeyPressed(VK_F3), kF4 = KeyPressed(VK_F4);
        bool kUp = KeyPressed(VK_UP), kDn = KeyPressed(VK_DOWN), kLf = KeyPressed(VK_LEFT), kRt = KeyPressed(VK_RIGHT);
        bool kEnter = KeyPressed(VK_RETURN), kQ = KeyPressed('Q'), kE = KeyPressed('E');
        PollMouse();
        g_k = KeyState();
        if (g_gameFocused) {
            if (kEnd) { g_running = false; g_changeGame = false; }
            if (kIns) g_menuOpen = !g_menuOpen;
            if (kF1) g_cfg.godmode = !g_cfg.godmode;
            if (kF2) g_cfg.vehRepair = !g_cfg.vehRepair;
            if (kF3) g_cfg.aimbot = !g_cfg.aimbot;
            if (kF4) ExecClipboard();
            if (g_menuOpen) {
                g_k.up = kUp; g_k.down = kDn; g_k.left = kLf; g_k.right = kRt; g_k.enter = kEnter;
                if (kQ) { g_tab = (g_tab + 4) % 5; g_sel = 0; }
                if (kE) { g_tab = (g_tab + 1) % 5; g_sel = 0; }
                if (!shown) g_k = KeyState();
            }
        }
        if (g_overlayWnd) SetClickThrough(!g_menuOpen);
        // --- console lines ---
        {
            std::vector<std::string> lines;
            {
                std::lock_guard<std::mutex> lk(g_conMx);
                while (!g_conQ.empty()) { lines.push_back(g_conQ.front()); g_conQ.pop_front(); }
            }
            for (auto& l : lines) HandleConsoleLine(l);
        }
        // --- data ---
        if (!g_demoMode) {
            if (now - lastLive >= 8) { lastLive = now; UpdateLiveGame(); }
            UpdateAimAssist();
        }
        else {
            UpdateDemo(simTime);
        }
        RunTicksAndKeys();
        // --- render ---
        if (shown && canvas.gr) {
            g_gfx = canvas.gr;
            Color clear = g_demoMode ? Color(g_menuOpen ? 215 : 185, 14, 16, 22)
                : (g_menuOpen ? Color(70, 0, 0, 0) : Color(0, 0, 0, 0));
            g_gfx->Clear(clear);
            DrawESP();
            DrawHud(fps);
            RunFrameCallbacks();
            DrawMenu();
            Present(canvas, g_ox, g_oy);
            g_wheel = 0;
            g_gfx = nullptr;
        }
        else {
            g_wheel = 0;
        }
        Sleep(3);
    }
    // clean up: restore god flag, release everything GDI+ related before shutdown
    if (!g_demoMode && g_hProcess && g_localPed) WriteMem<uint8_t>(g_localPed + off::GodFlag, 0);
    if (g_hProcess) CloseHandle(g_hProcess);
    g_hProcess = nullptr;
    g_base = 0; g_localPed = 0; g_demoMode = true;
    if (g_L) { lua_close(g_L); g_L = nullptr; }
    g_cbs.clear();
    canvas.Destroy();
    if (g_overlayWnd) { DestroyWindow(g_overlayWnd); g_overlayWnd = nullptr; }
    g_fReg = g_fBold = g_fTitle = g_fSmall = g_fMono = nullptr;
}
int main(int argc, char** argv) {
    SetProcessDPIAware();
    int preselect = -1;      // command-line shortcut: skip the launcher
    for (int i = 1; i < argc; ++i) {
        if (std::strcmp(argv[i], "--demo") == 0) {
            for (int g = 0; g < kGameCount; ++g) if (kGames[g].demo) preselect = g;
        }
        else if (std::strcmp(argv[i], "--gta5") == 0) preselect = 0;
    }
    std::printf("==============================================\n");
    std::printf("  NightmareProject\n");
    std::printf("==============================================\n");
    GdiplusStartupInput si;
    ULONG_PTR token = 0;
    if (GdiplusStartup(&token, &si, nullptr) != Ok) {
        std::printf("[!] GDI+ failed to start.\n");
        return 1;
    }
    while (true) {
        int idx = preselect >= 0 ? preselect : RunLauncher();
        preselect = -1;
        if (idx < 0 || idx >= kGameCount) break;           // launcher closed
        g_game = &kGames[idx];
        g_changeGame = false;
        std::printf("[+] Selected game: %ls\n", g_game->name);
        RunApp();                                          // all GDI+ objects of the run are destroyed inside
        if (!g_changeGame) break;                          // exit unless "Change game" was pressed
    }
    GdiplusShutdown(token);
    std::printf("[+] Shutdown complete.\n");
    std::fflush(stdout);
    ExitProcess(0);                 // don't wait on the console thread blocked in stdin
}