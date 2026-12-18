/* harth_native: the optional POSIX terminal driver behind the harth-native
 * rock.
 *
 * Implements the harth driver contract directly on fds 0/1:
 *
 *   rawmode(on)          switch stdin to raw input (VMIN=0, VTIME=1) or
 *                        restore the settings saved by the first rawmode(true)
 *   read(timeout_ms)     poll stdin for at most timeout_ms, then read up to
 *                        4096 bytes: "" on timeout, nil on EOF
 *   size()               window size from ioctl(1, TIOCGWINSZ) as cols, rows
 *                        (80, 24 when stdout is not a terminal)
 *   now_ms()             CLOCK_MONOTONIC in milliseconds, as a double
 *
 * Build it with `luarocks make native/harth-native-scm-1.rockspec`;
 * harth/drivers/native.lua is the Lua wrapper the framework uses.
 */

#define _DEFAULT_SOURCE /* cfmakeraw on glibc */

#include <errno.h>
#include <poll.h>
#include <string.h>
#include <sys/ioctl.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>

#include <lua.h>
#include <lauxlib.h>
#include <lualib.h>

#define READ_MAX 4096
#define DEFAULT_COLS 80
#define DEFAULT_ROWS 24

/* Settings captured by rawmode(true), restored by rawmode(false). */
static struct termios saved_termios;
static int has_saved = 0;

static int l_rawmode(lua_State *L) {
  if (lua_toboolean(L, 1)) {
    if (!has_saved) {
      if (tcgetattr(STDIN_FILENO, &saved_termios) != 0)
        return luaL_error(L, "tcgetattr: %s", strerror(errno));
      has_saved = 1;
    }
    struct termios raw = saved_termios;
    cfmakeraw(&raw);
    raw.c_cc[VMIN] = 0;  /* read returns whatever is available... */
    raw.c_cc[VTIME] = 1; /* ...after waiting at most 100ms for a byte */
    if (tcsetattr(STDIN_FILENO, TCSANOW, &raw) != 0)
      return luaL_error(L, "tcsetattr: %s", strerror(errno));
  } else if (has_saved) {
    if (tcsetattr(STDIN_FILENO, TCSANOW, &saved_termios) != 0)
      return luaL_error(L, "tcsetattr: %s", strerror(errno));
    has_saved = 0;
  }
  return 0;
}

static int l_read(lua_State *L) {
  int timeout = (int)luaL_checkinteger(L, 1);
  struct pollfd pfd = { .fd = STDIN_FILENO, .events = POLLIN };
  int ready;
  do {
    ready = poll(&pfd, 1, timeout);
  } while (ready < 0 && errno == EINTR);
  if (ready == 0) {
    lua_pushliteral(L, ""); /* timeout */
    return 1;
  }
  if (ready < 0)
    return luaL_error(L, "poll: %s", strerror(errno));

  char buf[READ_MAX];
  ssize_t n = read(STDIN_FILENO, buf, sizeof buf);
  if (n == 0) {
    lua_pushnil(L); /* EOF */
  } else if (n < 0) {
    if (errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR)
      lua_pushliteral(L, "");
    else
      return luaL_error(L, "read: %s", strerror(errno));
  } else {
    lua_pushlstring(L, buf, (size_t)n);
  }
  return 1;
}

static int l_size(lua_State *L) {
  struct winsize ws;
  if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == 0 && ws.ws_col > 0 && ws.ws_row > 0) {
    lua_pushinteger(L, ws.ws_col);
    lua_pushinteger(L, ws.ws_row);
  } else {
    lua_pushinteger(L, DEFAULT_COLS);
    lua_pushinteger(L, DEFAULT_ROWS);
  }
  return 2;
}

static int l_now_ms(lua_State *L) {
  struct timespec ts;
  if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0)
    return luaL_error(L, "clock_gettime: %s", strerror(errno));
  lua_pushnumber(L, (lua_Number)ts.tv_sec * 1000.0 + (lua_Number)ts.tv_nsec / 1e6);
  return 1;
}

static const luaL_Reg harth_native_lib[] = {
  { "now_ms", l_now_ms },
  { "rawmode", l_rawmode },
  { "read", l_read },
  { "size", l_size },
  { NULL, NULL },
};

int luaopen_harth_native(lua_State *L) {
  luaL_newlib(L, harth_native_lib);
  return 1;
}
