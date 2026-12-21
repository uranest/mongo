#!/bin/sh
# Start mongod on 127.0.0.1:27017. Download a matching build when mongod is missing.
set -e
ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
STORE=${MONGO_STORE:-/tmp/ura-mongo}
mkdir -p "$STORE/data" "$STORE/log" "$STORE/server"

OS=linux
ARCH=x86_64
uname_s=$(uname -s 2>/dev/null || echo unknown)
uname_m=$(uname -m 2>/dev/null || echo unknown)
case "$uname_s" in
    Darwin) OS=macos ;;
    Linux) OS=linux ;;
    MINGW*|MSYS*|CYGWIN*|Windows_NT) OS=windows ;;
esac
case "$uname_m" in
    x86_64|amd64|AMD64) ARCH=x86_64 ;;
    aarch64|arm64|ARM64) ARCH=arm64 ;;
    *) ARCH=$uname_m ;;
esac

port_open() {
    if command -v python3 >/dev/null 2>&1; then
        python3 -c "import socket,sys; s=socket.socket(); s.settimeout(0.3); sys.exit(0 if s.connect_ex(('127.0.0.1',27017))==0 else 1)"
        return
    fi
    if command -v nc >/dev/null 2>&1; then
        nc -z 127.0.0.1 27017 >/dev/null 2>&1
        return
    fi
    return 1
}

find_mongod() {
    if [ -n "$MONGOD" ] && [ -x "$MONGOD" ]; then
        echo "$MONGOD"
        return
    fi
    if command -v mongod >/dev/null 2>&1; then
        command -v mongod
        return
    fi
    for bin in "$STORE/server"/mongodb-*/bin/mongod "$STORE/server"/mongodb-*/bin/mongod.exe \
        "$STORE/server/bin/mongod" "$ROOT/native/mongod"; do
        [ -x "$bin" ] && echo "$bin" && return
    done
    return 1
}

download_mongod() {
    url=
    case "$OS-$ARCH" in
        linux-x86_64)
            url=https://fastdl.mongodb.org/linux/mongodb-linux-x86_64-ubuntu2204-7.0.16.tgz
            ;;
        linux-arm64)
            url=https://fastdl.mongodb.org/linux/mongodb-linux-aarch64-ubuntu2204-7.0.16.tgz
            ;;
        macos-x86_64)
            url=https://fastdl.mongodb.org/osx/mongodb-macos-x86_64-7.0.16.tgz
            ;;
        macos-arm64)
            url=https://fastdl.mongodb.org/osx/mongodb-macos-arm64-7.0.16.tgz
            ;;
        windows-x86_64)
            url=https://fastdl.mongodb.org/windows/mongodb-windows-x86_64-7.0.16.zip
            ;;
    esac
    [ -n "$url" ] || {
        echo "mongod: no prebuilt for $OS $ARCH; install MongoDB, then rerun make server" >&2
        return 1
    }
    echo "downloading mongod for $OS $ARCH"
    archive="$STORE/server/mongodb.pkg"
    curl -L --fail -o "$archive" "$url"
    case "$url" in
        *.tgz|*.tar.gz) tar -xzf "$archive" -C "$STORE/server" ;;
        *.zip)
            if command -v unzip >/dev/null 2>&1; then
                unzip -qo "$archive" -d "$STORE/server"
            else
                tar -xf "$archive" -C "$STORE/server"
            fi
            ;;
    esac
}

if port_open; then
    echo "mongod: already listening on 27017"
    exit 0
fi

bin=$(find_mongod || true)
if [ -z "$bin" ]; then
    download_mongod
    bin=$(find_mongod || true)
fi
[ -n "$bin" ] || {
    echo "mongod: not found" >&2
    exit 1
}

"$bin" --dbpath "$STORE/data" --bind_ip 127.0.0.1 --port 27017 \
    --logpath "$STORE/log/mongod.log" --pidfilepath "$STORE/mongod.pid" --fork
echo "mongod: $bin"
