#!/bin/sh
#-------------------------------------------------------------------------------------------------
# File:        q9env_test.sh
#
# Description: Tests q9env.sh in bash (and zsh when it is installed) against a small SDK tree:
#              Q9SDK, host letter, PATH, configuration check and the list of configurations.
# Owner:       afoe / cla
# Version:     0.10
#
# This file is part of the Q9-Forge repository. See https://github.com/Q9-Forge.
#
# Edition History
#---------+-----+--------------------------------------------------------------------------+------
# Date    | Ver.| Description                                                              | By
#---------+-----+--------------------------------------------------------------------------+------
# 26-12-02| 0.10| Initial version                                                          | cla
#---------+-----+--------------------------------------------------------------------------+------

here=$(cd "$(dirname "$0")/.." && pwd)

#-------------------------------------------------------------------------------------------------
# Function:    fail
# Description: Report a failed check and stop.
# Parameter:   $1                                      message
# Return:      does not return
#-------------------------------------------------------------------------------------------------
fail() { echo "q9env test FAILED: $1" >&2; exit 1; }

work=$(mktemp -d "${TMPDIR:-/tmp}/q9env.XXXXXX") || exit 1
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/sdk/Q9/SYS"
sdk=$(cd "$work/sdk" && pwd)
cp "$here/q9env.sh" "$sdk/q9env.sh"
printf '[ACA]\n[AQQ]\n[LQQ]\n[WQQ]\n[IQQ]\n[RQQ]\n[HGH]\n' > "$sdk/Q9/SYS/qmake.conf"

case "$(uname -s):$(uname -m)" in
    Darwin:arm64)  letter=A; dir=MACOS_ARM64;  foreign=LQQ ;;
    Darwin:x86_64) letter=I; dir=MACOS_X86_64; foreign=LQQ ;;
    Linux:x86_64)  letter=L; dir=LINUX_X86_64; foreign=AQQ ;;
    Linux:aarch64) letter=R; dir=LINUX_ARM64;  foreign=AQQ ;;
    *) echo "q9env test: skipped on this system"; exit 77 ;;
esac
mkdir -p "$sdk/DEVTOOLS/$dir/BIN"
export Q9_LOCAL_ENV="$work/nolocal.sh"

for shell in bash zsh; do
    command -v "$shell" >/dev/null 2>&1 || continue
    out=$(env -u Q9SDK "$shell" -c ". '$sdk/q9env.sh' ${letter}QQ; echo \"\$Q9SDK|\$Q9_HOST|\$Q9_HOSTDIR|\$Q9_CONFIG|\$PATH\"") \
        || fail "$shell: q9env.sh failed"
    result=$(printf '%s\n' "$out" | tail -1)
    case $result in "$sdk|$letter|$dir|${letter}QQ|$sdk/DEVTOOLS/$dir/BIN:"*) ;;
        *) fail "$shell: unexpected environment: $result" ;; esac

    "$shell" -c ". '$sdk/q9env.sh' $foreign" >/dev/null 2>&1 && fail "$shell: foreign configuration accepted"
    "$shell" -c ". '$sdk/q9env.sh' abc" >/dev/null 2>&1 && fail "$shell: invalid name accepted"
    list=$("$shell" -c ". '$sdk/q9env.sh' --list") || fail "$shell: --list failed"
    case $list in *"${letter}QQ"*) ;; *) fail "$shell: --list misses ${letter}QQ" ;; esac
done
echo "q9env test: OK"

