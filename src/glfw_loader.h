#ifndef GLFW_LOADER_H
#define GLFW_LOADER_H

#undef GLFW_DLL
#include <glfw3.h>
#include <stdbool.h>
#include <stdio.h>

#ifndef KISO_GLFW_DEBUG
    #define KISO_GLFW_DEBUG 1
#endif

#if KISO_GLFW_DEBUG
    #define KISO_GLFW_LOG(fmt, ...) \
        do { \
            fprintf(stderr, "[glfw_loader] " fmt "\n", ##__VA_ARGS__); \
            fflush(stderr); \
        } while (0)
#else
    #define KISO_GLFW_LOG(fmt, ...) ((void)0)
#endif

#define KISO_GLFW_FUNCTIONS(X) \
    X(glfwInitHint) \
    X(glfwInit) \
    X(glfwTerminate) \
    X(glfwGetError) \
    X(glfwDefaultWindowHints) \
    X(glfwWindowHint) \
    X(glfwCreateWindow) \
    X(glfwDestroyWindow) \
    X(glfwWindowShouldClose) \
    X(glfwSetWindowShouldClose) \
    X(glfwSetWindowCloseCallback) \
    X(glfwGetWindowUserPointer) \
    X(glfwSetWindowUserPointer) \
    X(glfwGetWindowPos) \
    X(glfwSetWindowPos) \
    X(glfwGetWindowSize) \
    X(glfwSetWindowSize) \
    X(glfwSetWindowSizeLimits) \
    X(glfwSetWindowAspectRatio) \
    X(glfwSetWindowSizeCallback) \
    X(glfwSetWindowMaximizeCallback) \
    X(glfwSetWindowIconifyCallback) \
    X(glfwSetWindowFocusCallback) \
    X(glfwMaximizeWindow) \
    X(glfwIconifyWindow) \
    X(glfwRestoreWindow) \
    X(glfwShowWindow) \
    X(glfwHideWindow) \
    X(glfwSetWindowIcon) \
    X(glfwSetWindowTitle) \
    X(glfwGetWindowTitle) \
    X(glfwGetMonitors) \
    X(glfwGetPrimaryMonitor) \
    X(glfwGetMonitorPos) \
    X(glfwGetMonitorName) \
    X(glfwGetVideoModes) \
    X(glfwGetVideoMode) \
    X(glfwSetWindowMonitor) \
    X(glfwGetCursorPos) \
    X(glfwSetCursorPos) \
    X(glfwSetInputMode) \
    X(glfwSetScrollCallback) \
    X(glfwSetMouseButtonCallback) \
    X(glfwSetCursorEnterCallback) \
    X(glfwGetKey) \
    X(glfwSetKeyCallback) \
    X(glfwSetCharCallback) \
    X(glfwPollEvents) \
    X(glfwGetWindowAttrib) \
    X(glfwGetMouseButton)

#define DECLARE_GLFW_PFN(fn) static typeof(fn) *pfn_##fn = nullptr;
KISO_GLFW_FUNCTIONS(DECLARE_GLFW_PFN)
#undef DECLARE_GLFW_PFN

static void kiso_clear_glfw_pfns(void) {
#define CLEAR_GLFW_PFN(fn) pfn_##fn = nullptr;
    KISO_GLFW_FUNCTIONS(CLEAR_GLFW_PFN)
#undef CLEAR_GLFW_PFN
}

#ifdef _WIN32
    #ifndef WIN32_LEAN_AND_MEAN
        #define WIN32_LEAN_AND_MEAN
    #endif
    #include <windows.h>

    static HMODULE kiso_glfw_handle = nullptr;

    static bool kiso_load_glfw_symbols(const char *lib_path) {
        if (kiso_glfw_handle) {
            KISO_GLFW_LOG("already loaded handle=%p", (void *)kiso_glfw_handle);
            return true;
        }
        if (!lib_path) {
            KISO_GLFW_LOG("lib_path is null");
            return false;
        }

        int wlen = MultiByteToWideChar(CP_UTF8, 0, lib_path, -1, nullptr, 0);
        if (wlen <= 0) {
            KISO_GLFW_LOG("MultiByteToWideChar failed err=%lu path=%s", GetLastError(), lib_path);
            return false;
        }

        wchar_t wpath[wlen];
        MultiByteToWideChar(CP_UTF8, 0, lib_path, -1, wpath, wlen);

        KISO_GLFW_LOG("LoadLibraryW path=%s", lib_path);
        kiso_glfw_handle = LoadLibraryW(wpath);
        if (!kiso_glfw_handle) {
            KISO_GLFW_LOG("LoadLibraryW failed err=%lu path=%s", GetLastError(), lib_path);
            return false;
        }

        int loaded = 0;
        #define LOAD_GLFW_SYM(fn) \
            SetLastError(0); \
            pfn_##fn = (typeof(fn)*)(void*)GetProcAddress(kiso_glfw_handle, #fn); \
            if (!pfn_##fn) { \
                KISO_GLFW_LOG("GetProcAddress failed sym=%s err=%lu after %d syms", #fn, GetLastError(), loaded); \
                kiso_clear_glfw_pfns(); \
                FreeLibrary(kiso_glfw_handle); \
                kiso_glfw_handle = nullptr; \
                return false; \
            } \
            loaded++;
        KISO_GLFW_FUNCTIONS(LOAD_GLFW_SYM)
        #undef LOAD_GLFW_SYM

        KISO_GLFW_LOG("loaded %d GLFW symbols from %s", loaded, lib_path);
        return true;
    }

    static void kiso_unload_glfw_symbols(void) {
        KISO_GLFW_LOG("unload handle=%p", (void *)kiso_glfw_handle);
        kiso_clear_glfw_pfns();
        if (kiso_glfw_handle) {
            FreeLibrary(kiso_glfw_handle);
            kiso_glfw_handle = nullptr;
        }
    }
#else
    #include <dlfcn.h>

    static void *kiso_glfw_handle = nullptr;

    static bool kiso_load_glfw_symbols(const char *lib_path) {
        if (kiso_glfw_handle) {
            KISO_GLFW_LOG("already loaded handle=%p", kiso_glfw_handle);
            return true;
        }
        if (!lib_path) {
            KISO_GLFW_LOG("lib_path is null");
            return false;
        }

        (void)dlerror();
        KISO_GLFW_LOG("dlopen path=%s", lib_path);
        kiso_glfw_handle = dlopen(lib_path, RTLD_NOW | RTLD_LOCAL);
        if (!kiso_glfw_handle) {
            const char *err = dlerror();
            KISO_GLFW_LOG("dlopen failed path=%s err=%s", lib_path, err ? err : "(null)");
            return false;
        }

        int loaded = 0;
        #define LOAD_GLFW_SYM(fn) \
            (void)dlerror(); \
            pfn_##fn = (typeof(fn)*)dlsym(kiso_glfw_handle, #fn); \
            if (!pfn_##fn) { \
                const char *err = dlerror(); \
                KISO_GLFW_LOG("dlsym failed sym=%s err=%s after %d syms", #fn, err ? err : "(null)", loaded); \
                kiso_clear_glfw_pfns(); \
                dlclose(kiso_glfw_handle); \
                kiso_glfw_handle = nullptr; \
                return false; \
            } \
            loaded++;
        KISO_GLFW_FUNCTIONS(LOAD_GLFW_SYM)
        #undef LOAD_GLFW_SYM

        KISO_GLFW_LOG("loaded %d GLFW symbols from %s", loaded, lib_path);
        return true;
    }

    static void kiso_unload_glfw_symbols(void) {
        KISO_GLFW_LOG("unload handle=%p", kiso_glfw_handle);
        kiso_clear_glfw_pfns();
        if (kiso_glfw_handle) {
            (void)dlerror();
            if (dlclose(kiso_glfw_handle) != 0) {
                const char *err = dlerror();
                KISO_GLFW_LOG("dlclose failed err=%s", err ? err : "(null)");
            }
            kiso_glfw_handle = nullptr;
        }
    }
#endif

#define glfwInitHint                  pfn_glfwInitHint
#define glfwInit                      pfn_glfwInit
#define glfwTerminate                 pfn_glfwTerminate
#define glfwGetError                  pfn_glfwGetError
#define glfwDefaultWindowHints        pfn_glfwDefaultWindowHints
#define glfwWindowHint                pfn_glfwWindowHint
#define glfwCreateWindow              pfn_glfwCreateWindow
#define glfwDestroyWindow             pfn_glfwDestroyWindow
#define glfwWindowShouldClose         pfn_glfwWindowShouldClose
#define glfwSetWindowShouldClose      pfn_glfwSetWindowShouldClose
#define glfwSetWindowCloseCallback    pfn_glfwSetWindowCloseCallback
#define glfwGetWindowUserPointer      pfn_glfwGetWindowUserPointer
#define glfwSetWindowUserPointer      pfn_glfwSetWindowUserPointer
#define glfwGetWindowPos              pfn_glfwGetWindowPos
#define glfwSetWindowPos              pfn_glfwSetWindowPos
#define glfwGetWindowSize             pfn_glfwGetWindowSize
#define glfwSetWindowSize             pfn_glfwSetWindowSize
#define glfwSetWindowSizeLimits       pfn_glfwSetWindowSizeLimits
#define glfwSetWindowAspectRatio      pfn_glfwSetWindowAspectRatio
#define glfwSetWindowSizeCallback     pfn_glfwSetWindowSizeCallback
#define glfwSetWindowMaximizeCallback pfn_glfwSetWindowMaximizeCallback
#define glfwSetWindowIconifyCallback  pfn_glfwSetWindowIconifyCallback
#define glfwSetWindowFocusCallback    pfn_glfwSetWindowFocusCallback
#define glfwMaximizeWindow            pfn_glfwMaximizeWindow
#define glfwIconifyWindow             pfn_glfwIconifyWindow
#define glfwRestoreWindow             pfn_glfwRestoreWindow
#define glfwShowWindow                pfn_glfwShowWindow
#define glfwHideWindow                pfn_glfwHideWindow
#define glfwSetWindowIcon             pfn_glfwSetWindowIcon
#define glfwSetWindowTitle            pfn_glfwSetWindowTitle
#define glfwGetWindowTitle            pfn_glfwGetWindowTitle
#define glfwGetMonitors               pfn_glfwGetMonitors
#define glfwGetPrimaryMonitor         pfn_glfwGetPrimaryMonitor
#define glfwGetMonitorPos             pfn_glfwGetMonitorPos
#define glfwGetMonitorName            pfn_glfwGetMonitorName
#define glfwGetVideoModes             pfn_glfwGetVideoModes
#define glfwGetVideoMode              pfn_glfwGetVideoMode
#define glfwSetWindowMonitor          pfn_glfwSetWindowMonitor
#define glfwGetCursorPos              pfn_glfwGetCursorPos
#define glfwSetCursorPos              pfn_glfwSetCursorPos
#define glfwSetInputMode              pfn_glfwSetInputMode
#define glfwSetScrollCallback         pfn_glfwSetScrollCallback
#define glfwSetMouseButtonCallback    pfn_glfwSetMouseButtonCallback
#define glfwSetCursorEnterCallback    pfn_glfwSetCursorEnterCallback
#define glfwGetKey                    pfn_glfwGetKey
#define glfwSetKeyCallback            pfn_glfwSetKeyCallback
#define glfwSetCharCallback           pfn_glfwSetCharCallback
#define glfwPollEvents                pfn_glfwPollEvents
#define glfwGetWindowAttrib           pfn_glfwGetWindowAttrib
#define glfwGetMouseButton            pfn_glfwGetMouseButton

#endif // GLFW_LOADER_H
