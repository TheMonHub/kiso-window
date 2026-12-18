---@class kisoWindow
local M = {}

local ffi = require("ffi")

ffi.cdef[[
typedef struct GLFWwindow GLFWwindow;

typedef enum {
    kWayland = 0,
    kX11 = 1,
    kAnyPlatform = 2
} LinuxPlatform;

typedef enum {
    kNoOpenGl = 0,
    kOpenGl = 1,
    kOpenGlEs = 2,
} OpenGlApi;

typedef enum {
    kWindowed,
    kBorderlessFullscreen,
    kExclusiveFullscreen
} WindowMode;

typedef struct {
    int width;
    int height;
    const char *title;
    int resizable;
    int visible;
    int decorated;
    int focused;
    int floating;
    int maximized;
    int transparent;
    int auto_minimize;
    int mouse_passthrough;
    int focus_on_show;

    int opengl_api;
    int opengl_major;
    int opengl_minor;

    int monitor_index;
    WindowMode mode;
    int refresh_rate;
} WindowCreateOption;

typedef struct {
    int x;
    int y;
} Vector2;

typedef struct {
    double x;
    double y;
} Vector2Double;

typedef enum {
    kOk,
    kOkCancel,
    kYesNo,
    kYesNoCancel
} MessageBoxOptionType;

typedef enum {
    kCancel = 0,
    kYes = 1,
    kNo = 2,
} MessageBoxOption;

typedef enum {
    kInfo,
    kWarning,
    kError,
    kQuestion
} MessageBoxIcon;

typedef enum {
    kNormal = 0x00034001,
    kHidden = 0x00034002,
    kLocked = 0x00034003
} MouseMode;

typedef struct {
    int width;
    int height;
    int refresh_rate;
    int red_bits;
    int green_bits;
    int blue_bits;
} VideoMode;

typedef struct {
    int index;
    const char *name;
    int x;
    int y;
    int width;
    int height;
    int refresh_rate;
    bool is_primary;
} MonitorInfo;

int Initialize(LinuxPlatform linux_platform);
void Finalize();
void GetGlfwError(const char **error);

GLFWwindow *CreateWindow(const WindowCreateOption *option);

MonitorInfo *GetMonitors(int *count);

void SetWindowMode(GLFWwindow *window, WindowMode mode, int monitor_index, int width, int height, int refresh_rate);
WindowMode GetWindowMode(GLFWwindow *window);

VideoMode *GetAvailableVideoModes(int monitor_index, int *count);
VideoMode GetCurrentVideoMode(int monitor_index);

int GetWindowMonitorIndex(GLFWwindow *window);

int ShouldWindowClose(GLFWwindow *window);
void SetWindowShouldClose(GLFWwindow *window, int shouldClose);
void SetWindowCloseCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window));

void DestroyWindow(GLFWwindow *window);

Vector2 GetWindowPos(GLFWwindow *window);
void SetWindowPos(GLFWwindow *window, const Vector2 *position);

Vector2 GetWindowSize(GLFWwindow *window);
void SetWindowSize(GLFWwindow *window, const Vector2 *size);

Vector2Double GetCursorPos(GLFWwindow *window);
void SetCursorPos(GLFWwindow *window, const Vector2Double *size);

void Maximize(GLFWwindow *window);
void Minimize(GLFWwindow *window);
void Restore(GLFWwindow *window);

void Show(GLFWwindow *window);
void Hide(GLFWwindow *window);

const char *SetIcon(GLFWwindow *window, const unsigned char* image_buffer, int byte_length);
void SetTitle(GLFWwindow *window, const char* title);
const char *GetTitle(GLFWwindow *window);

int ShowMessageBox(const char *title, const char *description, MessageBoxOptionType options, MessageBoxIcon type, MessageBoxOption default_option);
const char *ShowFileDialog(const char *title, const char *default_path, const char **filters, int filter_size, const char *filter_desc, int multiple_select);
const char *ShowSaveFileDialog(const char *title, const char *default_path, const char **filters, int filter_size, const char *filter_desc);
const char *ShowSelectFolderDialog(const char *title, const char *default_path);
const char *ShowInputBox(const char *title, const char *message, const char *default_input);

void SetMouseScrollCallbaack(GLFWwindow *window, void(*callback)(GLFWwindow *window, double xoffset, double yoffset));
void SetMouseButtonCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int button, int action, int mods));
void SetMouseMode(GLFWwindow *window, MouseMode mode);

void SetWindowFocusCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int focused));
void SetMouseFocusCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int entered));

void SetMaximizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int maximized));
void SetMinimizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int iconified));

void SetResizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int width, int height));
void SetResizeLimits(GLFWwindow *window, const Vector2 *min, const Vector2 *max);
void SetResizeAspectRatio(GLFWwindow *window, const Vector2 *ratio);

void SetRawInputCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int key, int scancode, int action, int mods));
void SetInputCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, unsigned int codepoint));
int GetKeyPressed(GLFWwindow *window, int key);
void SetKeyCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int key, int scancode, int action, int mods));

void PollEvents();
]]

local path, err = kiso.searchKaf("kiso-window", kiso.cpath)
if not path then
    error(err)
end

local libPath = kiso.getLibRealPath(path)
if not libPath then
    error("Unable to extract native library '" .. err .. "'")
end

local lib = ffi.load(libPath)

--- Kiso window enumerators.
--- @class kisoWindowEnum
kiso.enum.window = {}

--- Linux-only option on what display server to use.
--- @enum PlatformPreference
kiso.enum.window.platformPreference = {
    --- Prefer X11
    X11 = ffi.C.kX11,
    --- Prefer Wayland
    Wayland = ffi.C.kWayland,
    --- Any platform
    Any = ffi.C.kAnyPlatform
}

--- OpenGL rendering API.
--- @enum OpenGlApi
kiso.enum.window.openGlApi = {
    --- No OpenGL
    NoOpenGl = ffi.C.kNoOpenGl,
    --- OpenGL
    OpenGl = ffi.C.kOpenGl,
    --- OpenGL ES
    OpenGlEs = ffi.C.kOpenGlEs
}

--- Window display mode.
--- @enum WindowMode
kiso.enum.window.mode = {
    --- Windowed mode
    Windowed = ffi.C.kWindowed,
    --- Borderless fullscreen
    BorderlessFullscreen = ffi.C.kBorderlessFullscreen,
    --- Exclusive fullscreen
    ExclusiveFullscreen = ffi.C.kExclusiveFullscreen
}

---@class WindowCreateOption
---@field width integer?
---@field height integer?
---@field title string?
---@field resizable boolean?
---@field visible boolean?
---@field decorated boolean?
---@field focused boolean?
---@field floating boolean?
---@field maximized boolean?
---@field transparent boolean?
---@field auto_minimize boolean?
---@field mouse_passthrough boolean?
---@field focus_on_show boolean?
---@field opengl_api OpenGlApi?
---@field opengl_major integer?
---@field opengl_minor integer?
---@field monitor_index integer?
---@field mode WindowMode?
---@field refresh_rate integer?

---@class WindowHandle

--- Initialize the module
--- @param platform PlatformPreference? Prefer which display server if on Linux. Default to Any.
function M.init(platform)
    if platform == nil then
        platform = kiso.enum.window.platformPreference.Any
    end
    local isEnum = false
    for _, v in pairs(kiso.enum.window.platformPreference) do
        if v == platform then
            isEnum = true
            break
        end
    end
    if not isEnum then
        error("Invalid parameter passed to KisoWindow")
    end
    lib.Initialize(platform)
end

local function parseCreateOption(options)
    options = options or {}

    return {
        width = options.width or 800,
        height = options.height or 600,
        title = options.title or "Window",

        resizable = options.resizable ~= false,
        visible = options.visible ~= false,
        decorated = options.decorated ~= false,
        focused = options.focused ~= false,
        floating = options.floating or false,
        maximized = options.maximized or false,
        transparent = options.transparent or false,
        auto_minimize = options.auto_minimize ~= false,
        mouse_passthrough = options.mouse_passthrough or false,
        focus_on_show = options.focus_on_show ~= false,

        opengl_api = options.opengl_api or kiso.enum.window.openGlApi.OpenGl,
        opengl_major = options.opengl_major or 3,
        opengl_minor = options.opengl_minor or 3,

        monitor_index = options.monitor_index or 0,
        mode = options.mode or kiso.enum.window.mode.Windowed,
        refresh_rate = options.refresh_rate or 0
    }
end

--- @param option WindowCreateOption? Option for creating the window.
--- @return WindowHandle? Handle Created window handled. Returns nil if failed.
function M.new(option)
    option = parseCreateOption(option)
    local ffiOption = ffi.new("WindowCreateOption", option)
    return lib.CreateWindow(ffiOption)
end

return M
