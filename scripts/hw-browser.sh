#!/bin/bash
# 华为云开发者成长中心：执行用浏览器启动器
#
# 作用：用本机 Chrome 起一个受控浏览器实例，自动继承当前环境的出口代理，
#      并加上受限环境必需的 --no-sandbox。
#
# 用法：
#   ./hw-browser.sh open https://grow.developer.huaweicloud.com/
#   ./hw-browser.sh snapshot
#   ./hw-browser.sh click e12
#   ./hw-browser.sh eval '() => document.title'
#   ./hw-browser.sh close-all
#
# 环境变量：
#   HW_PROFILE  浏览器数据目录，默认 /tmp/hw-grow-profile（保留登录态用）
#   HW_SESSION  playwright-cli 会话名，默认 hw

set -u

CLI_HOME="${HW_CLI_HOME:-$HOME/.workbuddy/tools/pwcli}"
CLI="$CLI_HOME/node_modules/.bin/playwright-cli"
PROFILE="${HW_PROFILE:-/tmp/hw-grow-profile}"
SESSION="${HW_SESSION:-hw}"
CONFIG="$CLI_HOME/pwcli.gen.json"

if [ ! -x "$CLI" ]; then
  echo "未找到 playwright-cli，尝试安装到 $CLI_HOME ..." >&2
  mkdir -p "$CLI_HOME" || exit 1
  ( cd "$CLI_HOME" && npm init -y >/dev/null 2>&1 && npm i @playwright/cli --no-audit --no-fund >/dev/null 2>&1 )
  [ -x "$CLI" ] || { echo "playwright-cli 安装失败" >&2; exit 1; }
fi

PROXY="${HTTPS_PROXY:-${https_proxy:-${HTTP_PROXY:-${http_proxy:-}}}}"
mkdir -p "$PROFILE"

# 端口探活：环境变量里的代理端口每个会话都会轮换，上一次启动时抓到的端口
# 很可能已经失效。若不可用，回退到 macOS 系统代理，再不行回退直连。
port_of() { echo "${1##*:}" | tr -dc '0-9'; }
is_alive() {
  local p; p="$(port_of "$1")"
  [ -n "$p" ] || return 1
  nc -z -G 1 127.0.0.1 "$p" >/dev/null 2>&1
}
SYS_PROXY=""
_http_enable="$(scutil --proxy 2>/dev/null | awk '/HTTPEnable/{print $3}')"
_http_port="$(scutil --proxy 2>/dev/null | awk '/HTTPPort/{print $3}')"
if [ "$_http_enable" = "1" ] && [ -n "$_http_port" ]; then
  SYS_PROXY="http://127.0.0.1:$_http_port"
fi

if [ -n "$PROXY" ] && ! is_alive "$PROXY"; then
  echo "代理 $PROXY 不可达，改用系统代理 ${SYS_PROXY:-无}" >&2
  if [ -n "$SYS_PROXY" ] && is_alive "$SYS_PROXY"; then
    PROXY="$SYS_PROXY"
  else
    PROXY=""
  fi
fi

# 会话管理类子命令不接受 --config，直接透传；只有 open 需要带配置起浏览器
case "${1:-}" in
  open)
    ;;
  *)
    exec "$CLI" -s="$SESSION" "$@"
    ;;
esac

# 依据当前代理动态生成配置：代理端口每个会话都会变，不能写死
if [ -n "$PROXY" ]; then
  cat > "$CONFIG" <<EOF
{
  "browser": {
    "browserName": "chromium",
    "userDataDir": "$PROFILE",
    "launchOptions": {
      "channel": "chrome",
      "headless": false,
      "args": ["--no-sandbox", "--disable-dev-shm-usage", "--proxy-server=$PROXY", "--proxy-bypass-list=<-loopback>"]
    }
  },
  "outputMode": "stdout",
  "timeouts": { "action": 20000, "navigation": 90000 }
}
EOF
  exec "$CLI" -s="$SESSION" --config="$CONFIG" "$@"
else
  cat > "$CONFIG" <<EOF
{
  "browser": {
    "browserName": "chromium",
    "userDataDir": "$PROFILE",
    "launchOptions": {
      "channel": "chrome",
      "headless": false,
      "args": ["--no-sandbox", "--disable-dev-shm-usage"]
    }
  },
  "outputMode": "stdout",
  "timeouts": { "action": 20000, "navigation": 90000 }
}
EOF
  exec "$CLI" -s="$SESSION" --config="$CONFIG" "$@"
fi
