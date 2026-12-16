#include "kiso_window.h"

#define STB_IMAGE_IMPLEMENTATION
#include <stb_image.h>
#include <tinyfiledialogs.h>
#include <GLFW/glfw3.h>

int Initialize(const LinuxPlatform linux_platform) {
#ifdef __linux__
    glfwInitHint(GLFW_PLATFORM, x11_or_wayland ? GLFW_PLATFORM_X11 : GLFW_PLATFORM_WAYLAND);
#endif
    return glfwInit();
}

void Finalize() {
    return glfwTerminate();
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

    return glfwCreateWindow(option->width, option->height, option->title, nullptr, nullptr);
}

int ShouldWindowClose(GLFWwindow *window) {
    return glfwWindowShouldClose(window);
}

void SetWindowShouldClose(GLFWwindow *window, const int shouldClose) {
    glfwSetWindowShouldClose(window, shouldClose);
}

void SetWindowCloseCallback(GLFWwindow *window, const GLFWwindowclosefun callback) {
    glfwSetWindowCloseCallback(window, callback);
}

void DestroyWindow(GLFWwindow *window) {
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

void SetMouseScrollCallbaack(GLFWwindow *window, void(*callback)(GLFWwindow *window, double xoffset, double yoffset)) {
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

void SetRawInputCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int key, int scancode, int action, int mods)) {
    glfwSetKeyCallback(window, callback);
}

void SetInputCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, unsigned int codepoint)) {
    glfwSetCharCallback(window, callback);
}

int GetKeyPressed(GLFWwindow *window, int key) {
    return glfwGetKey(window, GLFW_KEY_W);
}

void SetKeyCallback(GLFWwindow *window, void(*callback)(GLFWwindow *window, int key, int scancode, int action, int mods)) {
    glfwSetKeyCallback(window, callback);
}

void PollEvents() {
    glfwPollEvents();
}