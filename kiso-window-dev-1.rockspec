package = "kiso-window"
version = "dev-1"

source = {
    url = "git+https://github.com/TheMonHub/kiso-window",
    branch = "master"
}
description = {
    homepage = "https://github.com/TheMonHub/kiso-window",
    license = "Apache-2.0"
}

dependencies = {
    "lua == 5.1"
}

build = {
    type = "cmake",
    variables = {
        INST_LIBDIR = "$(LIBDIR)",
        INST_LUADIR = "$(LUADIR)",
        LUA_INCDIR = "$(LUA_INCDIR)",
    }
}
