#ifndef KISO_WINDOW_H
#define KISO_WINDOW_H

#include "glfw_loader.h"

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

#endif // KISO_WINDOW_H
