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

bool LoadGlfw(const char *glfw_lib_path);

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

local glfwPath, glfwErr = kiso.searchKaf("glfw", kiso.cpath)
if not glfwPath then
    error(glfwErr)
end

local glfwLibPath = kiso.getLibRealPath(glfwPath)
if not glfwLibPath then
    error("Unable to extract GLFW native library '" .. glfwPath .. "'")
end

local _ = ffi.load(glfwLibPath, true)

local path, err = kiso.searchKaf("kiso-window-ffi", kiso.cpath)
if not path then
    error(err)
end

local libPath = kiso.getLibRealPath(path)
if not libPath then
    error("Unable to extract native library '" .. path .. "'")
end

local lib = ffi.load(libPath)
if not lib.LoadGlfw(glfwLibPath) then
    error("Unable to load GLFW symbols from '" .. glfwLibPath .. "'")
end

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

--- @class WindowCreateOption
--- Initial width of the window in screen coordinates. Overridden by the target monitor's desktop width in borderless fullscreen. Defaults to `800`.
--- @field width integer?
--- Initial height of the window in screen coordinates. Overridden by the target monitor's desktop height in borderless fullscreen. Defaults to `600`.
--- @field height integer?
--- UTF-8 encoded window title displayed in the title bar. Defaults to `"Window"`.
--- @field title string?
--- Whether the windowed-mode window can be resized by the user. Defaults to `true`.
--- @field resizable boolean?
--- Whether the window is initially visible upon creation. Defaults to `true`.
--- @field visible boolean?
--- Whether the window has standard OS decorations (border, title bar, close widget). Defaults to `true`.
--- @field decorated boolean?
--- Whether the window is given input focus when created. Defaults to `true`.
--- @field focused boolean?
--- Whether the windowed-mode window stays above other regular windows (always-on-top). Defaults to `false`.
--- @field floating boolean?
--- Whether the windowed-mode window is maximized upon creation. Defaults to `false`.
--- @field maximized boolean?
--- Whether the window framebuffer supports per-pixel alpha transparency. Defaults to `false`.
--- @field transparent boolean?
--- Whether a fullscreen window automatically minimizes on focus loss. Defaults to `true`.
--- @field auto_minimize boolean?
--- Whether mouse input passes through the window to windows behind it. Defaults to `false`.
--- @field mouse_passthrough boolean?
--- Whether the window takes input focus when shown. Defaults to `true`.
--- @field focus_on_show boolean?
--- Graphics client API to initialize. Defaults to `kiso.enum.window.openGlApi.OpenGl`.
--- @field opengl_api OpenGlApi?
--- Client API major version number to request (ignored when `opengl_api` is `NoOpenGl`). Defaults to `3`.
--- @field opengl_major integer?
--- Client API minor version number to request (ignored when `opengl_api` is `NoOpenGl`). Defaults to `3`.
--- @field opengl_minor integer?
--- Zero-based index of the target monitor for fullscreen modes (`0` is the primary monitor). Defaults to `0`.
--- @field monitor_index integer?
--- Display mode of the window. Defaults to `kiso.enum.window.mode.Windowed`.
--- @field mode WindowMode?
--- Desired refresh rate in Hz for exclusive fullscreen mode (`0` or negative lets the system pick the best match). Ignored in windowed and borderless fullscreen modes. Defaults to `0`.
--- @field refresh_rate integer?

--- Window handle.
--- Internally a pointer to GLFWwindow.
--- @class WindowHandle: ffi.cdata*

--- Get error related to the module GLFW internals.
--- @return string ErrorMessage The error message
function M.getGlfwError()
    local error = ffi.new("const char *[1]")
    lib.GetGlfwError(error)
    return ffi.string(error[0])
end

--- Finalize the module.
--- This function is automatically appended to kiso.callbacks.onExit when initializing.
function M.fini()
    lib.Finalize()
end

function M.pollEvents()
    lib.PollEvents()
end

--- Initialize the module.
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
    if lib.Initialize(platform) != 1 then
        error(M.getGlfwError())
    end
    table.insert(kiso.callbacks.onExit, M.fini)
    table.insert(kiso.callbacks.preUpdate, M.pollEvents)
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

--- Create a new window.
--- @param option WindowCreateOption? Option for creating the window.
--- @return WindowHandle? Handle Created window handled. Returns nil if failed.
function M.new(option)
    option = parseCreateOption(option)
    local ffiOption = ffi.new("WindowCreateOption", option)
    local window = lib.CreateWindow(ffiOption)

    if window == nil then
        return nil
    end

    local callback
    callback = function()
        if lib.ShouldWindowClose(window) == 1 then
            lib.DestroyWindow(window)
            for i, v in ipairs(kiso.callbacks.postUpdate) do
                if v == callback then
                    table.remove(kiso.callbacks.postUpdate, i)
                    break
                end
            end
        end
    end
    table.insert(kiso.callbacks.postUpdate, callback)

    return window
end



return M
