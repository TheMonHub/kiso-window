#include "kiso_window.h"

#define STB_IMAGE_IMPLEMENTATION
#include <stb_image.h>
#include <tinyfiledialogs.h>

typedef struct {
    WindowMode current_mode;
    int saved_x;
    int saved_y;
    int saved_width;
    int saved_height;
} WindowState;

static GLFWwindow **g_windows = nullptr;
static int g_window_count = 0;
static int g_window_capacity = 0;

static bool RegisterWindow(GLFWwindow *window) {
    if (g_window_count == g_window_capacity) {
        const int new_capacity = g_window_capacity ? g_window_capacity * 2 : 8;
        GLFWwindow **grown = realloc(g_windows, sizeof(GLFWwindow *) * (size_t)new_capacity);
        if (!grown) {
            return false;
        }
        g_windows = grown;
        g_window_capacity = new_capacity;
    }
    g_windows[g_window_count++] = window;
    return true;
}

static void UnregisterWindow(const GLFWwindow *window) {
    for (int i = 0; i < g_window_count; i++) {
        if (g_windows[i] == window) {
            g_windows[i] = g_windows[--g_window_count];
            return;
        }
    }
}

static GLFWmonitor *GetCurrentMonitor(GLFWwindow *window) {
    int monitor_count;
    GLFWmonitor **monitors = glfwGetMonitors(&monitor_count);
    if (!monitors || monitor_count == 0) {
        return glfwGetPrimaryMonitor();
    }

    int wx, wy, ww, wh;
    glfwGetWindowPos(window, &wx, &wy);
    glfwGetWindowSize(window, &ww, &wh);

    GLFWmonitor *best_monitor = glfwGetPrimaryMonitor();
    int best_overlap = 0;

    for (int i = 0; i < monitor_count; i++) {
        int mx, my;
        glfwGetMonitorPos(monitors[i], &mx, &my);
        const GLFWvidmode *mode = glfwGetVideoMode(monitors[i]);
        if (!mode) continue;

        const int overlap_x = (wx + ww < mx + mode->width ? wx + ww : mx + mode->width) - (wx > mx ? wx : mx);
        const int overlap_y = (wy + wh < my + mode->height ? wy + wh : my + mode->height) - (wy > my ? wy : my);

        if (overlap_x > 0 && overlap_y > 0) {
            const int overlap = overlap_x * overlap_y;
            if (overlap > best_overlap) {
                best_overlap = overlap;
                best_monitor = monitors[i];
            }
        }
    }

    return best_monitor;
}

static GLFWmonitor *ResolveMonitor(GLFWwindow *window, const int monitor_index) {
    int count = 0;
    GLFWmonitor **monitors = glfwGetMonitors(&count);
    if (!monitors || count <= 0) {
        return glfwGetPrimaryMonitor();
    }

    if (monitor_index >= 0 && monitor_index < count) {
        return monitors[monitor_index];
    }

    return window ? GetCurrentMonitor(window) : glfwGetPrimaryMonitor();
}

bool LoadGlfw(const char *glfw_lib_path) {
    return kiso_load_glfw_symbols(glfw_lib_path);
}

int Initialize(const LinuxPlatform linux_platform) {
#ifdef __linux__
    if (linux_platform == kAnyPlatform) {
        glfwInitHint(GLFW_PLATFORM, GLFW_ANY_PLATFORM);
    } else {
        glfwInitHint(GLFW_PLATFORM, linux_platform ? GLFW_PLATFORM_X11 : GLFW_PLATFORM_WAYLAND);
    }
#endif
    return glfwInit();
}

void Finalize() {
    while (g_window_count > 0) {
        DestroyWindow(g_windows[g_window_count - 1]);
    }
    free(g_windows);
    glfwTerminate();
    kiso_unload_glfw_symbols();
}

void GetGlfwError(const char **error) {
    glfwGetError(error);
}

GLFWwindow *CreateWindow(const WindowCreateOption *option) {
    glfwDefaultWindowHints();

    glfwWindowHint(GLFW_RESIZABLE, option->resizable ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_VISIBLE, option->visible ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_DECORATED, option->decorated ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_FOCUSED, option->focused ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_FLOATING, option->floating ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_MAXIMIZED, option->maximized ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_TRANSPARENT_FRAMEBUFFER, option->transparent ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_AUTO_ICONIFY, option->auto_minimize ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_MOUSE_PASSTHROUGH, option->mouse_passthrough ? GLFW_TRUE : GLFW_FALSE);
    glfwWindowHint(GLFW_FOCUS_ON_SHOW, option->focus_on_show ? GLFW_TRUE : GLFW_FALSE);

    switch (option->opengl_api) {
        case kNoOpenGl:
            glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API);
            break;
        case kOpenGl:
            glfwWindowHint(GLFW_CLIENT_API, GLFW_OPENGL_API);
            glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, option->opengl_major);
            glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, option->opengl_minor);

            const bool is_3_2_or_higher = option->opengl_major > 3 || (option->opengl_major == 3 && option->opengl_minor >= 2);

            if (is_3_2_or_higher) {
                glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);
#ifdef __APPLE__
                glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GLFW_TRUE);
#endif
            }
            break;
        case kOpenGlEs:
            glfwWindowHint(GLFW_CLIENT_API, GLFW_OPENGL_ES_API);
            glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, option->opengl_major);
            glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, option->opengl_minor);
            break;
        default:
            return nullptr;
    }

    GLFWmonitor *monitor = nullptr;
    int width = option->width;
    int height = option->height;

    if (option->mode == kBorderlessFullscreen) {
        monitor = ResolveMonitor(nullptr, option->monitor_index);
        const GLFWvidmode *vidmode = glfwGetVideoMode(monitor);
        if (!vidmode) {
            return nullptr;
        }
        glfwWindowHint(GLFW_RED_BITS, vidmode->redBits);
        glfwWindowHint(GLFW_GREEN_BITS, vidmode->greenBits);
        glfwWindowHint(GLFW_BLUE_BITS, vidmode->blueBits);
        glfwWindowHint(GLFW_REFRESH_RATE, vidmode->refreshRate);
        width = vidmode->width;
        height = vidmode->height;
    } else if (option->mode == kExclusiveFullscreen) {
        monitor = ResolveMonitor(nullptr, option->monitor_index);
        glfwWindowHint(GLFW_REFRESH_RATE, option->refresh_rate > 0 ? option->refresh_rate : GLFW_DONT_CARE);
    }

    GLFWwindow *window = glfwCreateWindow(width, height, option->title, monitor, nullptr);
    if (!window) {
        return nullptr;
    }

    WindowState *state = malloc(sizeof(WindowState));
    if (state) {
        state->current_mode = option->mode;
        state->saved_x = 100;
        state->saved_y = 100;
        state->saved_width = option->width;
        state->saved_height = option->height;

        if (option->mode == kWindowed) {
            glfwGetWindowPos(window, &state->saved_x, &state->saved_y);
        }
        glfwSetWindowUserPointer(window, state);
    }

    if (!RegisterWindow(window)) {
        free(glfwGetWindowUserPointer(window));
        glfwDestroyWindow(window);
        return nullptr;
    }
    return window;
}

MonitorInfo *GetMonitors(int *count) {
    if (!count) return nullptr;
    *count = 0;

    int glfw_count = 0;
    GLFWmonitor **monitors = glfwGetMonitors(&glfw_count);
    if (!monitors || glfw_count <= 0) return nullptr;

    MonitorInfo *list = malloc(sizeof(MonitorInfo) * (size_t)glfw_count);
    if (!list) return nullptr;

    const GLFWmonitor *primary = glfwGetPrimaryMonitor();

    for (int i = 0; i < glfw_count; i++) {
        int x = 0, y = 0;
        glfwGetMonitorPos(monitors[i], &x, &y);
        const GLFWvidmode *mode = glfwGetVideoMode(monitors[i]);

        list[i] = (MonitorInfo){
            .index = i,
            .name = glfwGetMonitorName(monitors[i]),
            .x = x,
            .y = y,
            .width = mode ? mode->width : 0,
            .height = mode ? mode->height : 0,
            .refresh_rate = mode ? mode->refreshRate : 0,
            .is_primary = (monitors[i] == primary)
        };
    }

    *count = glfw_count;
    return list;
}

void SetWindowMode(GLFWwindow *window, const WindowMode mode, const int monitor_index, const int width, const int height, const int refresh_rate) {
    WindowState *state = glfwGetWindowUserPointer(window);
    if (!state) return;

    if (state->current_mode == kWindowed && mode != kWindowed) {
        glfwGetWindowPos(window, &state->saved_x, &state->saved_y);
        glfwGetWindowSize(window, &state->saved_width, &state->saved_height);
    }

    GLFWmonitor *monitor = ResolveMonitor(window, monitor_index);
    const GLFWvidmode *vidmode = glfwGetVideoMode(monitor);

    switch (mode) {
        case kWindowed:
        {
            const int w = width > 0 ? width : state->saved_width;
            const int h = height > 0 ? height : state->saved_height;
            glfwSetWindowMonitor(window, nullptr, state->saved_x, state->saved_y, w, h, 0);
            break;
        }
        case kBorderlessFullscreen:
        {
            if (vidmode) {
                glfwSetWindowMonitor(
                    window,
                    monitor,
                    0,
                    0,
                    vidmode->width,
                    vidmode->height,
                    vidmode->refreshRate
                );
            }
            break;
        }
        case kExclusiveFullscreen:
        {
            const int w = width > 0 ? width : (vidmode ? vidmode->width : state->saved_width);
            const int h = height > 0 ? height : (vidmode ? vidmode->height : state->saved_height);
            const int hz = refresh_rate > 0 ? refresh_rate : GLFW_DONT_CARE;
            glfwSetWindowMonitor(window, monitor, 0, 0, w, h, hz);
            break;
        }
    }

    state->current_mode = mode;
}

WindowMode GetWindowMode(GLFWwindow *window) {
    const WindowState *state = (WindowState *)glfwGetWindowUserPointer(window);
    return state ? state->current_mode : kWindowed;
}

VideoMode *GetAvailableVideoModes(const int monitor_index, int *count) {
    if (!count) {
        return nullptr;
    }
    *count = 0;

    GLFWmonitor *monitor = ResolveMonitor(nullptr, monitor_index);
    if (!monitor) {
        return nullptr;
    }

    int glfw_count = 0;
    const GLFWvidmode *glfw_modes = glfwGetVideoModes(monitor, &glfw_count);
    if (!glfw_modes || glfw_count <= 0) {
        return nullptr;
    }

    VideoMode *modes = malloc(sizeof(VideoMode) * (size_t)glfw_count);
    if (!modes) {
        return nullptr;
    }

    for (int i = 0; i < glfw_count; i++) {
        modes[i] = (VideoMode){
            .width = glfw_modes[i].width,
            .height = glfw_modes[i].height,
            .refresh_rate = glfw_modes[i].refreshRate,
            .red_bits = glfw_modes[i].redBits,
            .green_bits = glfw_modes[i].greenBits,
            .blue_bits = glfw_modes[i].blueBits
        };
    }

    *count = glfw_count;
    return modes;
}

VideoMode GetCurrentVideoMode(const int monitor_index) {
    GLFWmonitor *monitor = ResolveMonitor(nullptr, monitor_index);
    const GLFWvidmode *mode = monitor ? glfwGetVideoMode(monitor) : nullptr;

    if (!mode) {
        return (VideoMode){0};
    }

    return (VideoMode){
        .width = mode->width,
        .height = mode->height,
        .refresh_rate = mode->refreshRate,
        .red_bits = mode->redBits,
        .green_bits = mode->greenBits,
        .blue_bits = mode->blueBits
    };
}

void FreeMonitors(MonitorInfo *monitors) {
    free(monitors);
}

void FreeVideoModes(VideoMode *modes) {
    free(modes);
}

int GetWindowMonitorIndex(GLFWwindow *window) {
    const GLFWmonitor *current = GetCurrentMonitor(window);
    int count = 0;
    GLFWmonitor **monitors = glfwGetMonitors(&count);
    for (int i = 0; i < count; i++) {
        if (monitors[i] == current) {
            return i;
        }
    }
    return 0;
}

int ShouldWindowClose(GLFWwindow *window) {
    return glfwWindowShouldClose(window);
}

void SetWindowShouldClose(GLFWwindow *window, const int shouldClose) {
    glfwSetWindowShouldClose(window, shouldClose);
}

void SetWindowCloseCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window)) {
    glfwSetWindowCloseCallback(window, callback);
}

void DestroyWindow(GLFWwindow *window) {
    UnregisterWindow(window);
    free(glfwGetWindowUserPointer(window));
    glfwDestroyWindow(window);
}

Vector2 GetWindowPos(GLFWwindow *window) {
    Vector2 vector;
    glfwGetWindowPos(window, &vector.x, &vector.y);
    return vector;
}

void SetWindowPos(GLFWwindow *window, const Vector2 *position) {
    glfwSetWindowPos(window, position->x, position->y);
}

Vector2 GetWindowSize(GLFWwindow *window) {
    Vector2 vector;
    glfwGetWindowSize(window, &vector.x, &vector.y);
    return vector;
}

void SetWindowSize(GLFWwindow *window, const Vector2 *size) {
    glfwSetWindowSize(window, size->x, size->y);
}

Vector2Double GetCursorPos(GLFWwindow *window) {
    Vector2Double vector;
    glfwGetCursorPos(window, &vector.x, &vector.y);
    return vector;
}

void SetCursorPos(GLFWwindow *window, const Vector2Double *size) {
    glfwSetCursorPos(window, size->x, size->y);
}

void Maximize(GLFWwindow *window) {
    glfwMaximizeWindow(window);
}

void Minimize(GLFWwindow *window) {
    glfwIconifyWindow(window);
}

void Restore(GLFWwindow *window) {
    glfwRestoreWindow(window);
}

void Show(GLFWwindow *window) {
    glfwShowWindow(window);
}

void Hide(GLFWwindow *window) {
    glfwHideWindow(window);
}

const char *SetIcon(GLFWwindow *window, const unsigned char* image_buffer, const int byte_length) {
    GLFWimage image;
    int channels;

    image.pixels = stbi_load_from_memory(image_buffer, byte_length, &image.width, &image.height, &channels, 4);

    if (image.pixels) {
        glfwSetWindowIcon(window, 1, &image);
        stbi_image_free(image.pixels);
        return nullptr;
    }

    return stbi_failure_reason();
}

void SetTitle(GLFWwindow *window, const char* title) {
    glfwSetWindowTitle(window, title);
}

const char *GetTitle(GLFWwindow *window) {
    return glfwGetWindowTitle(window);
}

static const char *MessageBoxOptionToString(const MessageBoxOptionType option) {
    switch (option) {
        case kOk:          return "ok";
        case kOkCancel:    return "okcancel";
        case kYesNo:       return "yesno";
        case kYesNoCancel: return "yesnocancel";
        default:           return "ok";
    }
}

static const char *MessageBoxIconToString(const MessageBoxIcon icon) {
    switch (icon) {
        case kInfo:     return "info";
        case kWarning:  return "warning";
        case kError:    return "error";
        case kQuestion: return "question";
        default:        return "info";
    }
}

int ShowMessageBox(const char *title, const char *description, const MessageBoxOptionType options, const MessageBoxIcon type, const MessageBoxOption default_option) {
    return tinyfd_messageBox(
        title,
        description,
        MessageBoxOptionToString(options),
        MessageBoxIconToString(type),
        default_option
    );
}

const char *ShowFileDialog(const char *title, const char *default_path, const char **filters, const int filter_size, const char *filter_desc, const int multiple_select) {
    return tinyfd_openFileDialog(
        title,
        default_path,
        filter_size,
        filters,
        filter_desc,
        multiple_select
    );
}

const char *ShowSaveFileDialog(const char *title, const char *default_path, const char **filters, const int filter_size, const char *filter_desc) {
    return tinyfd_saveFileDialog(
        title,
        default_path,
        filter_size,
        filters,
        filter_desc
    );
}

const char *ShowSelectFolderDialog(const char *title, const char *default_path) {
    return tinyfd_selectFolderDialog(
        title,
        default_path
    );
}

const char *ShowInputBox(const char *title, const char *message, const char *default_input) {
    return tinyfd_inputBox(
        title,
        message,
        default_input
    );
}

void SetMouseScrollCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, double xoffset, double yoffset)) {
    glfwSetScrollCallback(window, callback);
}

void SetMouseButtonCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int button, int action, int mods)) {
    glfwSetMouseButtonCallback(window, callback);
}

void SetMouseMode(GLFWwindow *window, const MouseMode mode) {
    glfwSetInputMode(window, GLFW_CURSOR, mode);
}

void SetWindowFocusCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int focused)) {
    glfwSetWindowFocusCallback(window, callback);
}

void SetMouseFocusCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int entered)) {
    glfwSetCursorEnterCallback(window, callback);
}

void SetMaximizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int maximized)) {
    glfwSetWindowMaximizeCallback(window, callback);
}

void SetMinimizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int iconified)) {
    glfwSetWindowIconifyCallback(window, callback);
}

void SetResizeCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int width, int height)) {
    glfwSetWindowSizeCallback(window, callback);
}

void SetResizeLimits(GLFWwindow *window, const Vector2 *min, const Vector2 *max) {
    glfwSetWindowSizeLimits(window, min->x, min->y, max->x, max->y);
}

void SetResizeAspectRatio(GLFWwindow *window, const Vector2 *ratio) {
    glfwSetWindowAspectRatio(window, ratio->x, ratio->y);
}

void SetCharCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, unsigned int codepoint)) {
    glfwSetCharCallback(window, callback);
}

int GetKeyPressed(GLFWwindow *window, const int key) {
    return glfwGetKey(window, key);
}

void SetKeyCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int key, int scancode, int action, int mods)) {
    glfwSetKeyCallback(window, callback);
}

void PollEvents() {
    glfwPollEvents();
}

bool IsWindowFocused(GLFWwindow *window) {
    return glfwGetWindowAttrib(window, GLFW_FOCUSED) == GLFW_TRUE;
}

bool IsWindowVisible(GLFWwindow *window) {
    return glfwGetWindowAttrib(window, GLFW_VISIBLE) == GLFW_TRUE;
}

bool IsWindowMaximized(GLFWwindow *window) {
    return glfwGetWindowAttrib(window, GLFW_MAXIMIZED) == GLFW_TRUE;
}

bool IsWindowIconified(GLFWwindow *window) {
    return glfwGetWindowAttrib(window, GLFW_ICONIFIED) == GLFW_TRUE;
}

bool IsMouseButtonDown(GLFWwindow *window, const int button) {
    return glfwGetMouseButton(window, button) == GLFW_PRESS;
}