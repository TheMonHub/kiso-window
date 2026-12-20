--- It is recommended to do
--- ```lua
--- kiso.window = require("kiso-window")
--- ```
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
    kLocked = 0x00034003,
    kCaptured = 0x00034004
} MouseMode;

typedef enum {
    kMouseButtonLeft = 0,
    kMouseButtonRight = 1,
    kMouseButtonMiddle = 2,
    kMouseButton4 = 3,
    kMouseButton5 = 4,
    kMouseButton6 = 5,
    kMouseButton7 = 6,
    kMouseButton8 = 7
} MouseButton;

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

void FreeMonitors(MonitorInfo *monitors);
void FreeVideoModes(VideoMode *modes);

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

void SetMouseScrollCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, double xoffset, double yoffset));
void SetMouseButtonCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int button, int action, int mods));
void SetMouseMode(GLFWwindow *window, MouseMode mode);

void SetWindowFocusCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int focused));
void SetMouseFocusCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int entered));

void SetMaximizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int maximized));
void SetMinimizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int iconified));

void SetResizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int width, int height));
void SetResizeLimits(GLFWwindow *window, const Vector2 *min, const Vector2 *max);
void SetResizeAspectRatio(GLFWwindow *window, const Vector2 *ratio);

void SetCharCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, unsigned int codepoint));
int GetKeyPressed(GLFWwindow *window, int key);
void SetKeyCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int key, int scancode, int action, int mods));

void PollEvents();

bool IsWindowFocused(GLFWwindow *window);
bool IsWindowVisible(GLFWwindow *window);
bool IsWindowMaximized(GLFWwindow *window);
bool IsWindowIconified(GLFWwindow *window);

bool IsMouseButtonDown(GLFWwindow *window, int button);
]]

local path, pathErr = kiso.searchKaf("kiso-window-ffi", kiso.cpath)
if not path then
    error(pathErr)
end

local libPath = kiso.getLibRealPath(path)
if not libPath then
    error("Unable to extract native library '" .. path .. "'")
end

local glfwLibPath = require("glfw")

local lib = ffi.load(libPath)
if not lib.LoadGlfw(glfwLibPath) then
    error("Unable to load GLFW symbols from '" .. glfwLibPath .. "'")
end

--- KISO window enumerators.
--- @class kisoWindowEnum
M.enum = {}

--- Linux-only option on what display server to use.
--- @enum PlatformPreference
M.enum.platformPreference = {
    --- Prefer X11.
    X11 = ffi.C.kX11,
    --- Prefer Wayland.
    Wayland = ffi.C.kWayland,
    --- Any platform.
    Any = ffi.C.kAnyPlatform
}

--- OpenGL rendering API.
--- @enum OpenGlApi
M.enum.openGlApi = {
    --- No OpenGL.
    NoOpenGl = ffi.C.kNoOpenGl,
    --- OpenGL.
    OpenGl = ffi.C.kOpenGl,
    --- OpenGL ES.
    OpenGlEs = ffi.C.kOpenGlEs
}

--- Window display mode.
--- @enum WindowMode
M.enum.mode = {
    --- Windowed mode.
    Windowed = ffi.C.kWindowed,
    --- Borderless fullscreen.
    BorderlessFullscreen = ffi.C.kBorderlessFullscreen,
    --- Exclusive fullscreen.
    ExclusiveFullscreen = ffi.C.kExclusiveFullscreen
}

--- Mouse mode
--- @enum MouseMode
M.enum.mouseMode = {
    --- Normal mode.
    Normal = ffi.C.kNormal,
    --- The mouse is hidden.
    Hidden = ffi.C.kHidden,
    --- The mouse is hidden and locked.
    Locked = ffi.C.kLocked,
    --- The mouse is visible but can't get outside the window.
    Captured = ffi.C.kCaptured
}

--- Mouse button
--- @enum MouseButton
M.enum.mouseButton = {
    --- Left mouse button.
    Left = ffi.C.kMouseButtonLeft,
    --- Right mouse button.
    Right = ffi.C.kMouseButtonRight,
    --- Middle mouse button.
    Middle = ffi.C.kMouseButtonMiddle,
    --- 1st extra mouse button.
    Extra1 = ffi.C.kMouseButton4,
    --- 2nd extra mouse button.
    Extra2 = ffi.C.kMouseButton5,
    --- 3rd extra mouse button.
    Extra3 = ffi.C.kMouseButton6,
    --- 4th extra mouse button.
    Extra4 = ffi.C.kMouseButton7,
    --- 5th extra mouse button.
    Extra5 = ffi.C.kMouseButton8
}

--- Key mapping to integer
--- @enum KeyMap
M.enum.keyMap = {
    SPACE = 32,
    APOSTROPHE = 39,
    COMMA = 44,
    MINUS = 45,
    PERIOD = 46,
    SLASH = 47,

    SEMICOLON = 59,
    EQUAL = 61,

    LEFT_BRACKET = 91,
    BACKSLASH = 92,
    RIGHT_BRACKET = 93,
    GRAVE_ACCENT = 96,
    WORLD_1 = 161,
    WORLD_2 = 162,

    ESCAPE = 256,
    ENTER = 257,
    TAB = 258,
    BACKSPACE = 259,
    INSERT = 260,
    DELETE = 261,

    RIGHT = 262,
    LEFT = 263,
    DOWN = 264,
    UP = 265,

    PAGE_UP = 266,
    PAGE_DOWN = 267,
    HOME = 268,
    END = 269,

    CAPS_LOCK = 280,
    SCROLL_LOCK = 281,
    NUM_LOCK = 282,
    PRINT_SCREEN = 283,
    PAUSE = 284,

    F1 = 290,
    F2 = 291,
    F3 = 292,
    F4 = 293,
    F5 = 294,
    F6 = 295,
    F7 = 296,
    F8 = 297,
    F9 = 298,
    F10 = 299,
    F11 = 300,
    F12 = 301,
    F13 = 302,
    F14 = 303,
    F15 = 304,
    F16 = 305,
    F17 = 306,
    F18 = 307,
    F19 = 308,
    F20 = 309,
    F21 = 310,
    F22 = 311,
    F23 = 312,
    F24 = 313,
    F25 = 314,

    KP_0 = 320,
    KP_1 = 321,
    KP_2 = 322,
    KP_3 = 323,
    KP_4 = 324,
    KP_5 = 325,
    KP_6 = 326,
    KP_7 = 327,
    KP_8 = 328,
    KP_9 = 329,

    KP_DECIMAL = 330,
    KP_DIVIDE = 331,
    KP_MULTIPLY = 332,
    KP_SUBTRACT = 333,
    KP_ADD = 334,
    KP_ENTER = 335,
    KP_EQUAL = 336,

    LEFT_SHIFT = 340,
    LEFT_CONTROL = 341,
    LEFT_ALT = 342,
    LEFT_SUPER = 343,

    RIGHT_SHIFT = 344,
    RIGHT_CONTROL = 345,
    RIGHT_ALT = 346,
    RIGHT_SUPER = 347,

    MENU = 348
}

--- State of key being pressed
--- @enum KeyPressState
M.enum.keyPressState = {
    --- The key is not pressed
    Release = 0,
    --- The key is pressed
    Press = 1,
    --- The key is pressed and is repeating character (usually from holding the key)
    Repeat = 2
}

--- Type of message box option
--- @enum MessageBoxOptionType
M.enum.messageBoxOptionType = {
    --- Message box with an OK button
    Ok = ffi.C.kOk,
    --- Message box with OK and cancel button
    OkCancel = ffi.C.kOkCancel,
    --- Message box with yes and no button
    YesNo = ffi.C.kYesNo,
    --- Message box with yes, no, and cancel button
    YesNoCancel = ffi.C.kYesNoCancel
}

--- The button that is pressed on message box
--- @enum MessageBoxOption
M.enum.messageBoxOption = {
    --- Cancel button
    Cancel = ffi.C.kCancel,
    --- Yes button
    Yes = ffi.C.kYes,
    --- No button
    No = ffi.C.kNo
}

--- Icon of message box
--- @enum MessageBoxIcon
M.enum.messageBoxIcon = {
    --- Information icon
    Info = ffi.C.kInfo,
    --- Warning icon
    Warning = ffi.C.kWarning,
    --- Error icon
    Error = ffi.C.kError,
    --- Question icon
    Question = ffi.C.kQuestion
}

local function orDontCare(value)
    if value == nil then
        return -1
    end
    return value
end

--- @class WindowCreateOption
--- Initial width of the window in screen coordinates. Overridden by the target monitor's desktop width in borderless fullscreen. Defaults to 800.
--- @field width integer?
--- Initial height of the window in screen coordinates. Overridden by the target monitor's desktop height in borderless fullscreen. Defaults to 600.
--- @field height integer?
--- UTF-8 encoded window title displayed in the title bar. Defaults to "Window".
--- @field title string?
--- Whether the windowed-mode window can be resized by the user. Defaults to true.
--- @field resizable boolean?
--- Whether the window is initially visible upon creation. Defaults to true.
--- @field visible boolean?
--- Whether the window has standard OS decorations (border, title bar, close widget). Defaults to true.
--- @field decorated boolean?
--- Whether the window is given input focus when created. Defaults to true.
--- @field focused boolean?
--- Whether the windowed-mode window stays above other regular windows (always-on-top). Defaults to false.
--- @field floating boolean?
--- Whether the windowed-mode window is maximized upon creation. Defaults to false.
--- @field maximized boolean?
--- Whether the window framebuffer supports per-pixel alpha transparency. Defaults to false.
--- @field transparent boolean?
--- Whether a fullscreen window automatically minimizes on focus loss. Defaults to true.
--- @field auto_minimize boolean?
--- Whether mouse input passes through the window to windows behind it. Defaults to false.
--- @field mouse_passthrough boolean?
--- Whether the window takes input focus when shown. Defaults to true.
--- @field focus_on_show boolean?
--- Graphics client API to initialize. Defaults to enum.openGlApi.OpenGl.
--- @field opengl_api OpenGlApi?
--- Client API major version number to request (ignored when opengl_api is NoOpenGl). Defaults to 3.
--- @field opengl_major integer?
--- Client API minor version number to request (ignored when opengl_api is NoOpenGl). Defaults to 3.
--- @field opengl_minor integer?
--- Zero-based index of the target monitor for fullscreen modes (0 is the primary monitor). Defaults to 0.
--- @field monitor_index integer?
--- Display mode of the window. Defaults to enum.mode.Windowed.
--- @field mode WindowMode?
--- Desired refresh rate (0 or negative lets the system pick the best match). Ignored in windowed and borderless fullscreen modes. Defaults to 0.
--- @field refresh_rate integer?

--- Window handle.
--- Internally a pointer to GLFWwindow.
--- @class WindowHandle: ffi.cdata*

--- Initialize the module.
--- @param platform PlatformPreference? Prefer which display server if on Linux. Default to Any.
function M.init(platform)
    if platform == nil then
        platform = M.enum.platformPreference.Any
    end
    local isEnum = false
    for _, v in pairs(M.enum.platformPreference) do
        if v == platform then
            isEnum = true
            break
        end
    end
    if not isEnum then
        error("Invalid parameter passed to KisoWindow")
    end
    if lib.Initialize(platform) ~= 1 then
        error(M.getGlfwError())
    end
    table.insert(kiso.callbacks.onExit, M.fini)
    table.insert(kiso.callbacks.preUpdate, M.pollEvents)
end

--- Finalize the module.
--- This function is automatically appended to kiso.callbacks.onExit when initializing.
function M.fini()
    lib.Finalize()
end

--- Poll the events.
--- This function is automatically appended to kiso.callbacks.preUpdate when initializing.
function M.pollEvents()
    lib.PollEvents()
end

--- Get error related to the module GLFW internals.
--- @return string ErrorMessage The error message
function M.getGlfwError()
    local error = ffi.new("const char *[1]")
    lib.GetGlfwError(error)
    if error[0] == nil then
        return ""
    end
    return ffi.string(error[0])
end

local callbackRegistry = {}
local callbackSetters = {}

local function getWindowKey(handle)
    return "KISO window | " .. tostring(ffi.cast("void *", handle))
end

local function freeCallbackEntry(entry)
    if entry and entry.cb then
        entry.cb:free()
        entry.cb = nil
    end
end

local function setCallback(handle, name, callbackType, setter, callback, transform)
    local key = getWindowKey(handle)
    local callbacks = callbackRegistry[key]

    if callback == nil then
        setter(handle, nil)
        if callbacks and callbacks[name] then
            freeCallbackEntry(callbacks[name])
            callbacks[name] = nil
            if next(callbacks) == nil then
                callbackRegistry[key] = nil
                callbackSetters[key] = nil
            end
        end
        return
    end

    assert(type(callback) == "function", "Callback must be a function or nil")

    local nativeCallback = ffi.cast(callbackType, function(_, ...)
        local ok, err
        if transform then
            ok, err = pcall(callback, transform(...))
        else
            ok, err = pcall(callback, ...)
        end
        if not ok then
            print("[KisoWindow] Callback error (" .. name .. "): " .. tostring(err))
        end
    end)

    setter(handle, nativeCallback)

    if not callbacks then
        callbacks = {}
        callbackRegistry[key] = callbacks
    else
        freeCallbackEntry(callbacks[name])
    end

    callbackSetters[key] = callbackSetters[key] or {}
    callbackSetters[key][name] = setter
    callbacks[name] = { cb = nativeCallback, setter = setter }
end

local function clearCallbacks(handle)
    local key = getWindowKey(handle)
    local callbacks = callbackRegistry[key]
    if callbacks then
        for name, entry in pairs(callbacks) do
            if entry.setter then
                entry.setter(handle, nil)
            end
            freeCallbackEntry(entry)
            callbacks[name] = nil
        end
        callbackRegistry[key] = nil
    end
    callbackSetters[key] = nil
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

        opengl_api = options.opengl_api or M.enum.openGlApi.OpenGl,
        opengl_major = options.opengl_major or 3,
        opengl_minor = options.opengl_minor or 3,

        monitor_index = options.monitor_index or 0,
        mode = options.mode or M.enum.mode.Windowed,
        refresh_rate = options.refresh_rate or -1,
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

    local callbackKey = getWindowKey(window)
    kiso.callbacks.postUpdate[callbackKey] = function()
        if lib.ShouldWindowClose(window) == 1 then
            clearCallbacks(window)
            lib.DestroyWindow(window)
            kiso.callbacks.postUpdate[callbackKey] = nil
        end
    end
    jit.off(kiso.callbacks.postUpdate[callbackKey])

    return window
end

--- Mark the window to be destroyed after the postUpdate callback run.
--- @param handle WindowHandle Window to be destroyed.
function M.destroy(handle)
    lib.SetWindowShouldClose(handle, 1)
end

--- Unmark the window from being destroyed if marked by destroy function or the user/os.
--- @param handle WindowHandle Window to keep alive.
function M.keepAlive(handle)
    lib.SetWindowShouldClose(handle, 0)
end

--- Represents a monitor information.
--- @class MonitorInformation
--- @field index integer Index of the monitor.
--- @field name string Name of the monitor or "".
--- @field x integer X position of the monitor in case there is multiple.
--- @field y integer Y position of the monitor in case there is multiple.
--- @field width integer Width of the monitor.
--- @field height integer Height of the monitor.
--- @field refreshRate integer Refresh rate of a monitor.
--- @field isPrimary boolean Is the monitor a primary monitor.

--- @return MonitorInformation
local function monitorToTable(monitor)
    return {
        index = monitor.index,
        name = monitor.name ~= nil and ffi.string(monitor.name) or "",
        x = monitor.x,
        y = monitor.y,
        width = monitor.width,
        height = monitor.height,
        refreshRate = monitor.refresh_rate,
        isPrimary = monitor.is_primary == 1,
    }
end

--- Get all monitor informations.
--- @return MonitorInformation[] MonitorInformation Information of the monitors.
function M.getMonitors()
    local count = ffi.new("int[1]", 0)
    local monitors = lib.GetMonitors(count)

    local result = {}

    if monitors == nil then
        return result
    end

    for i = 0, count[0] - 1 do
        result[#result + 1] = monitorToTable(monitors[i])
    end

    lib.FreeMonitors(monitors)

    return result
end

--- Represents a video mode information.
--- @class VideoModeInformation
--- @field width integer Width of the monitor.
--- @field height integer Height of the monitor.
--- @field refreshRate integer Refresh rate of a monitor.
--- @field redBits integer Bit depth of the color red.
--- @field greenBits integer Bit depth of the color green.
--- @field blueBits integer Bit depth of the color blue.

--- @return VideoModeInformation
local function videoModeToTable(mode)
    return {
        width = mode.width,
        height = mode.height,
        refreshRate = mode.refresh_rate,
        redBits = mode.red_bits,
        greenBits = mode.green_bits,
        blueBits = mode.blue_bits,
    }
end

--- @param monitorIndex integer Index of the monitor to query video mode information.
--- @return VideoModeInformation VideoModeInformation Information of the monitor's video modes.
function M.getAvailableVideoModes(monitorIndex)
    monitorIndex = monitorIndex or 0
    local count = ffi.new("int[1]", 0)
    local modes = lib.GetAvailableVideoModes(monitorIndex, count)
    local result = {}
    if modes == nil then
        return result
    end
    for i = 0, count[0] - 1 do
        result[#result + 1] = videoModeToTable(modes[i])
    end
    lib.FreeVideoModes(modes)
    return result
end

function M.getCurrentVideoMode(monitorIndex)
    monitorIndex = monitorIndex or 0
    local mode = lib.GetCurrentVideoMode(monitorIndex)
    if mode.width == 0 or mode.height == 0 then
        return nil
    end
    return videoModeToTable(mode)
end

--- Find the monitor that the window is on by the space they take on each monitor.
--- @param handle WindowHandle Window that you want to check.
--- @return integer Index of the monitor that the window is in the most.
function M.getMonitor(handle)
    return tonumber(lib.GetWindowMonitorIndex(handle)) or 0
end

--- Get position of a window.
--- @param handle WindowHandle Window to get the position.
--- @return { x: integer, y: integer } WindowPosition
function M.getPosition(handle)
    local pos = lib.GetWindowPos(handle)
    return {
        x = pos.x,
        y = pos.y
    }
end

--- Set position of a window.
--- @param handle WindowHandle Window to set the position.
--- @param position { x: integer, y: integer } Position to set to.
function M.setPosition(handle, position)
    local pos = ffi.new("Vector2", {
        x = position.x,
        y = position.y
    })
    lib.SetWindowPos(handle, pos)
end

--- Get size of a window.
--- @param handle WindowHandle Window to get the size.
--- @return { width: integer, height: integer } WindowSize
function M.getSize(handle)
    local size = lib.GetWindowSize(handle)
    return {
        width = size.x,
        height = size.y
    }
end

--- Set size of a window.
--- @param handle WindowHandle Window to set the size.
--- @param size { width: integer, height: integer } Size to set to.
function M.setSize(handle, size)
    local sizeNative = ffi.new("Vector2", {
        x = size.width,
        y = size.height
    })
    lib.SetWindowSize(handle, sizeNative)
end

--- Get title of a window.
--- @param handle WindowHandle Window to get the title.
--- @return string Title Window title.
function M.getTitle(handle)
    local title = lib.GetTitle(handle)
    return title ~= nil and ffi.string(title) or ""
end

--- Set title of a window.
--- @param handle WindowHandle Window to set the title.
--- @param title string Window title to set to
function M.setTitle(handle, title)
    lib.SetTitle(handle, title)
end

--- Set icon of a window.
--- @param handle WindowHandle Window to set the icon.
--- @param imageData string Window icon to set to in byte from PNG or other format directly.
--- @return string? Error Error if there's any.
function M.setIcon(handle, imageData)
    if type(imageData) ~= "string" or #imageData == 0 then
        return "Invalid icon data"
    end
    local error = lib.SetIcon(
        handle,
        ffi.cast("const unsigned char *", imageData),
        #imageData
    )

    return error ~= nil and ffi.string(error) or nil
end

--- Set mode of a window.
--- @param handle WindowHandle Window to set the icon.
--- @param mode WindowMode? Mode of the window. Default to windowed.
--- @param monitorIndex integer? Index of a monitor to move to if not windowed mode. Default to 0.
--- @param width integer? Width of the window if windowed mode. Default to 1280.
--- @param height integer? Height of the window if windowed mode. Default to 720.
--- @param refreshRate integer? Refresh rate of a window. -1 for letting the OS decide it. Default to -1.
function M.setMode(handle, mode, monitorIndex, width, height, refreshRate)
    mode = mode or M.enum.mode.Windowed
    monitorIndex = monitorIndex or 0
    width = width or 1280
    height = height or 720
    refreshRate = orDontCare(refreshRate)

    lib.SetWindowMode(
        handle,
        mode,
        monitorIndex,
        width,
        height,
        refreshRate
    )
end

--- Get whether if the window is fullscreen, windowed, or borderless fullscreen.
--- @param handle WindowHandle Window to get the current mode.
--- @return WindowMode Mode Current mode of the window.
function M.getMode(handle)
    --- @type WindowMode
    return tonumber(lib.GetWindowMode(handle))
end

--- Maximize the window.
--- @param handle WindowHandle Window to maximize.
function M.maximize(handle)
    lib.Maximize(handle)
end

--- Minimize the window.
--- @param handle WindowHandle Window to minimize.
function M.minimize(handle)
    lib.Minimize(handle)
end

--- Restore the window from maximize or minimize.
--- @param handle WindowHandle Window to restore.
function M.restore(handle)
    lib.Restore(handle)
end

--- Show the window.
--- @param handle WindowHandle Window to show.
function M.show(handle)
    lib.Show(handle)
end

--- Hide the window.
--- @param handle WindowHandle Window to hide.
function M.hide(handle)
    lib.Hide(handle)
end

--- Get position of a cursor inside a window relative to the window.
--- The result value will not be capped to the window if the mouse mode is locked.
--- @param handle WindowHandle Window to get the position of a cursor.
--- @return { x: number, y: number } CursorPosition Position of a cursor.
function M.getCursorPosition(handle)
    local pos = lib.GetCursorPos(handle)
    return {
        x = pos.x,
        y = pos.y
    }
end

--- Set position of a cursor inside a window relative to the window.
--- @param handle WindowHandle Window to set the position of a cursor.
--- @param position { x: number, y: number } Position of a cursor to set to.
function M.setCursorPosition(handle, position)
    local pos = ffi.new("Vector2Double", {
        x = position.x,
        y = position.y
    })
    lib.SetCursorPos(handle, pos)
end

--- Set mode of a mouse/cursor.
--- @param handle WindowHandle Window to set the mode of a mouse/cursor.
--- @param mode MouseMode Mode of a mouse/cursor to set to.
function M.setMouseMode(handle, mode)
    mode = mode or M.enum.mouseMode.Normal
    lib.SetMouseMode(handle, mode)
end

--- Get if a mouse button is down.
--- @param handle WindowHandle Window to check a mouse button input.
--- @param button MouseButton Button to check.
--- @return boolean IsDown Is the mouse button down.
function M.isMouseButtonDown(handle, button)
    return lib.IsMouseButtonDown(handle, button) == 1
end

local function getKeyCode(key)
    if type(key) == "number" then
        return key
    end

    if type(key) ~= "string" then
        return nil
    end

    key = string.upper(key)

    if #key == 1 and key:match("%a") then
        return string.byte(key)
    end

    if #key == 1 and key:match("%d") then
        return string.byte(key)
    end

    return M.enum.keyMap[key]
end

--- Get if a key is pressed.
--- @param handle WindowHandle What window to check.
--- @param key integer|string|KeyMap Key to check.
--- @return boolean IsPressed Is the key pressed.
function M.getKeyPressed(handle, key)
    local keyCode = getKeyCode(key)
    assert(keyCode, "Unknown key: " .. tostring(key))
    return tonumber(lib.GetKeyPressed(handle, keyCode)) == 1
end

--- Set limit of the window resize. Use nil if setting it to unlimited.
--- @param handle WindowHandle What window to enforce the limit.
--- @param min { width: integer?, height: integer? } Minimum size.
--- @param max { width: integer?, height: integer? } Maximum size.
function M.setResizeLimits(handle, min, max)
    local minSmth = ffi.new("Vector2", {
        x = orDontCare(min.width),
        y = orDontCare(min.height),
    })
    local maxSmth = ffi.new("Vector2", {
        x = orDontCare(max.width),
        y = orDontCare(min.height),
    })
    lib.SetResizeLimits(handle, minSmth, maxSmth)
end

--- Set aspect ratio of the window that it should be in when resized. Set both to nil to remove the limit.
--- @param handle WindowHandle What window to enforce the aspect ratio.
--- @param numerator integer? Numerator of the aspect ratio.
--- @param denominator integer? Denominator of the aspect ratio.
function M.setResizeAspectRatio(handle, numerator, denominator)
    if numerator == nil and denominator == nil then
        numerator = -1
        denominator = -1
    else
        assert(type(numerator) == "number" and type(denominator) == "number",
            "Aspect ratio requires either both numerator and denominator or both nil")
    end

    local ratio = ffi.new("Vector2", {
        x = numerator,
        y = denominator
    })
    lib.SetResizeAspectRatio(handle, ratio)
end

--- Show a message box and wait for its result.
--- @param title string Title of the message box.
--- @param description string Description of the message box.
--- @param options MessageBoxOptionType? Option that will appear on the message box.
--- @param icon MessageBoxIcon? Icon that will show on the message box.
--- @param defaultOption MessageBoxOption? Default option that will be selected (but not confirm).
--- @return MessageBoxOption Result Result of the message box option. Will never be cancel if type YesNo is selected.
function M.showMessageBox(title, description, options, icon, defaultOption)
    title = title or "Message Box"
    description = description or ""

    options = options or M.enum.messageBoxOptionType.Ok
    icon = icon or M.enum.messageBoxIcon.Info
    defaultOption = defaultOption or M.enum.messageBoxOption.Cancel

    local result = tonumber(lib.ShowMessageBox(
        title,
        description,
        options,
        icon,
        defaultOption
    ))
    if result == M.enum.messageBoxOption.Cancel and options == M.enum.messageBoxOptionType.YesNo then
        return M.enum.messageBoxOption.No
    end

    if result == M.enum.messageBoxOption.Yes then
        return M.enum.messageBoxOption.Yes
    elseif result == M.enum.messageBoxOption.No then
        return M.enum.messageBoxOption.No
    end
    return M.enum.messageBoxOption.Cancel
end

local function parseFilePaths(result)
    local paths = {}

    for filePath in result:gmatch("[^|]+") do
        paths[#paths + 1] = filePath
    end

    return paths
end

--- Show an open-file dialog.
--- @param title string? Dialog title. Defaults to "Open File".
--- @param defaultPath string? Initial directory or file path. Defaults to "".
--- @param filters string[]? File filter patterns (e.g. { "*.png", "*.jpg" }). Each entry is a glob pattern.
--- @param filterDescription string? Description displayed for the file filter (e.g. "Image Files").
--- @param multipleSelect boolean? Allow selecting multiple files. Defaults to false.
--- @return string|string[]|nil Result Selected path(s), or nil if cancelled.
function M.showFileDialog(title, defaultPath, filters, filterDescription, multipleSelect)
    filters = filters or {}
    local filterArray = nil

    if #filters > 0 then
        filterArray = ffi.new("const char *[?]", #filters)
        for i, filter in ipairs(filters) do
            filterArray[i - 1] = filter
        end
    end

    local result = lib.ShowFileDialog(
        title or "Open File",
        defaultPath or "",
        filterArray,
        #filters,
        filterDescription or "",
        multipleSelect and 1 or 0
    )

    if result == nil then
        return nil
    end

    local selected = ffi.string(result)

    if selected == "" then
        return nil
    end

    if multipleSelect then
        return parseFilePaths(selected)
    end

    return selected
end

--- Show a save-file dialog.
--- @param title string? Dialog title. Defaults to "Save File".
--- @param defaultPath string? Initial directory or file path. Defaults to "".
--- @param filters string[]? File filter patterns (e.g. { "*.png", "*.jpg" }). Each entry is a glob pattern.
--- @param filterDescription string? Description displayed for the file filter (e.g. "Image Files").
--- @return string? Path Selected save path, or nil if cancelled.
function M.showSaveFileDialog(title, defaultPath, filters, filterDescription)
    filters = filters or {}
    local filterArray = nil

    if #filters > 0 then
        filterArray = ffi.new("const char *[?]", #filters)

        for i, filter in ipairs(filters) do
            filterArray[i - 1] = filter
        end
    end

    local result = lib.ShowSaveFileDialog(
        title or "Save File",
        defaultPath or "",
        filterArray,
        #filters,
        filterDescription or ""
    )

    return result ~= nil and ffi.string(result) or nil
end

--- Show a folder-selection dialog.
--- @param title string? Title of the select folder dialog.
--- @param defaultPath string? Default path.
--- @return string? Path Selected folder path, or nil if cancelled.
function M.showSelectFolderDialog(title, defaultPath)
    local result = lib.ShowSelectFolderDialog(
        title or "Select Folder",
        defaultPath or ""
    )
    return result ~= nil and ffi.string(result) or nil
end

--- Show a text-input dialog.
--- @param title string? Title of the input box.
--- @param message string? Message or description.
--- @param defaultInput string? Text to show on input before the input is being typed. nil for hidden input box for password if supported.
--- @return string? Input Entered text, or nil if cancelled.
function M.showInputBox(title, message, defaultInput)
    local result = lib.ShowInputBox(
        title,
        message,
        defaultInput
    )
    return result ~= nil and ffi.string(result) or nil
end

--- Set the window close callback.
--- Triggers when the user or the OS wants to close the window.
--- @param handle WindowHandle
--- @param callback fun()?
function M.setCloseCallback(handle, callback)
    setCallback(
        handle,
        "close",
        "void(*)(GLFWwindow *)",
        lib.SetWindowCloseCallback,
        callback
    )
end

--- Set the mouse scroll callback.
--- @param handle WindowHandle
--- @param callback fun(xOffset: number, yOffset: number)?
function M.setMouseScrollCallback(handle, callback)
    setCallback(
        handle,
        "mouseScroll",
        "void(*)(GLFWwindow *, double, double)",
        lib.SetMouseScrollCallback,
        callback
    )
end

--- Set the mouse button callback.
--- @param handle WindowHandle
--- @param callback fun(button: integer, action: integer, mods: integer)?
function M.setMouseButtonCallback(handle, callback)
    setCallback(
        handle,
        "mouseButton",
        "void(*)(GLFWwindow *, int, int, int)",
        lib.SetMouseButtonCallback,
        callback
    )
end

local function intToBool(v)
    return v ~= 0
end

--- Set the window focus callback.
--- @param handle WindowHandle
--- @param callback fun(focused: boolean)?
function M.setWindowFocusCallback(handle, callback)
    setCallback(
        handle,
        "windowFocus",
        "void(*)(GLFWwindow *, int)",
        lib.SetWindowFocusCallback,
        callback,
        intToBool
    )
end

--- Set the mouse focus callback.
--- @param handle WindowHandle
--- @param callback fun(entered: boolean)?
function M.setMouseFocusCallback(handle, callback)
    setCallback(
        handle,
        "mouseFocus",
        "void(*)(GLFWwindow *, int)",
        lib.SetMouseFocusCallback,
        callback,
        intToBool
    )
end

--- Set the window maximize callback.
--- @param handle WindowHandle
--- @param callback fun(maximized: boolean)?
function M.setMaximizeCallback(handle, callback)
    setCallback(
        handle,
        "maximize",
        "void(*)(GLFWwindow *, int)",
        lib.SetMaximizeCallback,
        callback,
        intToBool
    )
end

--- Set the window minimize callback.
--- @param handle WindowHandle
--- @param callback fun(iconified: boolean)?
function M.setMinimizeCallback(handle, callback)
    setCallback(
        handle,
        "minimize",
        "void(*)(GLFWwindow *, int)",
        lib.SetMinimizeCallback,
        callback,
        intToBool
    )
end

--- Set the window resize callback.
--- @param handle WindowHandle
--- @param callback fun(width: integer, height: integer)?
function M.setResizeCallback(handle, callback)
    setCallback(
        handle,
        "resize",
        "void(*)(GLFWwindow *, int, int)",
        lib.SetResizeCallback,
        callback
    )
end

--- Set the Unicode character input callback.
--- @param handle WindowHandle
--- @param callback fun(codepoint: integer)?
function M.setCharCallback(handle, callback)
    setCallback(
        handle,
        "char",
        "void(*)(GLFWwindow *, unsigned int)",
        lib.SetCharCallback,
        callback
    )
end

--- Set the keyboard key callback.
--- @param handle WindowHandle
--- @param callback fun(key: integer, scancode: integer, action: integer, mods: integer)?
function M.setKeyCallback(handle, callback)
    setCallback(
        handle,
        "key",
        "void(*)(GLFWwindow *, int, int, int, int)",
        lib.SetKeyCallback,
        callback
    )
end

--- Checks whether the window is visible.
---@param handle WindowHandle
---@return boolean
function M.isVisible(handle)
    return lib.IsWindowVisible(handle)
end

--- Checks whether the window is maximized.
---@param handle WindowHandle
---@return boolean
function M.isMaximized(handle)
    return lib.IsWindowMaximized(handle)
end

--- Checks whether the window is minimized.
---@param handle WindowHandle
---@return boolean
function M.isMinimized(handle)
    return lib.IsWindowIconified(handle)
end

--- Checks whether the window has input focus.
--- @param handle WindowHandle
--- @return boolean
function M.isFocused(handle)
    return lib.IsWindowFocused(handle)
end

-- Any function that could possibly trigger the callback should have jit.off() because yes.
for _, func in ipairs({
    M.setSize,
    M.setPosition,
    M.maximize,
    M.minimize,
    M.restore,
    M.show,
    M.hide,
    M.setMode,
    M.setTitle,
    M.pollEvents
}) do
    jit.off(func)
end

return M
