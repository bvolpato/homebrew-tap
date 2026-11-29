#!/bin/sh
# Install Blitz for the current user on macOS or Linux.
set -eu

fail() {
    printf 'Blitz: %s\n' "$*" >&2
    exit 1
}

# Finish reading the script before making changes when it is piped to sh.
main() {
    version=0.4.0
    tag=blitz-v$version
    program=blitz
    platform=$(uname -s):$(uname -m)
    case $platform in
        Darwin:arm64|Darwin:x86_64)
            os=$(/usr/bin/sw_vers -productVersion)
            [ "${os%%.*}" -ge 26 ] || fail "This app needs macOS 26 or later."
            build=macos-universal
            program=Blitz.app/Contents/Helpers/blitz
            expected=7d1bf3cd7091f1eb8575c21e8662a233dc9073395e00433e7444083d1ae1f7bf
            ;;
        Linux:x86_64)
            build=linux-x86_64-musl
            expected=cb13797048e1762638ed42c0bffd48a81fe81068726cb6b2359cf2d0c11b178e
            ;;
        Linux:aarch64|Linux:arm64)
            build=linux-aarch64-musl
            expected=38d5212f35e4b89ba194ab900cd6b4c23c9e8cef09d8a37f84223aed48b922a3
            ;;
        *) fail "Unsupported platform $platform. Blitz needs macOS or Linux on ARM64 or x86-64." ;;
    esac

    case ${HOME:-} in
        /*) ;;
        *) fail "Set HOME to your home directory." ;;
    esac
    bin=$HOME/.local/bin
    base=$HOME/.local/opt/blitz
    dest=$base/$version
    command_path=$bin/blitz
    active=$(command -v blitz || :)
    if [ -n "$active" ] && [ "$active" != "$command_path" ]; then
        fail "Found $active. If you use Homebrew, run brew upgrade bvolpato/tap/blitz and then blitz setup app."
    fi

    # Replace only a command linked to a release installed by this script.
    previous=
    if [ -e "$command_path" ] || [ -L "$command_path" ]; then
        previous=$(readlink "$command_path") || fail "Move $command_path aside before installing."
        old=${previous%/"$program"}
        [ "$old" != "$previous" ] && [ "${old%/*}" = "$base" ] && [ -f "$old/.blitz-sha256" ] ||
            fail "$command_path belongs to another installation. Update that installation or move the link aside."
    fi
    if [ "$build" = macos-universal ]; then
        app=$HOME/Applications/Blitz.app
        if [ -e "$app" ] || [ -L "$app" ]; then
            target=$(readlink "$app" || :)
            case $target in
                "$base"/*/Blitz.app)
                    mark=$(/usr/bin/xattr -ps com.bvolpato.blitz.shortcut "$app" 2>/dev/null || :)
                    [ "$mark" = com.bvolpato.blitz.app ] || fail "$app is an existing shortcut. Move it aside first."
                    ;;
                *) fail "$app already exists. Update that copy or move it aside first." ;;
            esac
        fi
        if [ -z "${BLITZ_HOME:-}" ] && [ -e /Applications/Blitz.app ]; then
            fail "Blitz is already in /Applications. Update that copy or move it aside first."
        fi
    fi

    mkdir -p "$base" "$bin"
    work=$(mktemp -d "$base/.install.XXXXXXXX")
    trap 'rm -rf "$work"' EXIT
    trap 'exit 1' HUP INT TERM
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        [ ! -L "$dest" ] && [ -f "$dest/.blitz-sha256" ] && [ "$(cat "$dest/.blitz-sha256")" = "$expected" ] ||
            fail "Move $dest aside before installing."
        package=$dest
    else
        file=$tag-$build.tar.gz
        url=https://github.com/bvolpato/homebrew-tap/releases/download/$tag/$file
        printf 'Downloading Blitz %s for %s.\n' "$version" "$platform"
        curl -fLsS --proto '=https' --proto-redir '=https' --retry 3 -o "$work/$file" "$url"
        if command -v sha256sum >/dev/null 2>&1; then
            digest=$(sha256sum < "$work/$file")
        else
            digest=$(shasum -a 256 < "$work/$file")
        fi
        [ "${digest%% *}" = "$expected" ] || fail "The SHA-256 checksum did not match. The download was discarded."
        package=$work/release
        mkdir "$package"
        tar -xzf "$work/$file" -C "$package"
        printf '%s\n' "$expected" > "$package/.blitz-sha256"
    fi
    if [ "$build" = macos-universal ]; then
        /usr/bin/codesign --verify --deep --strict "$package/Blitz.app"
        /usr/bin/codesign --verify --strict "$package/$program"
    fi
    [ "$("$package/$program" --version)" = "blitz $version" ] || fail "Unexpected version in $package."
    if [ "$package" != "$dest" ]; then
        [ ! -e "$dest" ] && [ ! -L "$dest" ] || fail "$dest appeared during setup. Run the installer again."
        mv "$package" "$dest"
    fi

    if [ -z "$previous" ]; then
        [ ! -e "$command_path" ] && [ ! -L "$command_path" ] || fail "$command_path appeared during setup."
        ln -s "$dest/$program" "$command_path"
    else
        [ "$(readlink "$command_path")" = "$previous" ] || fail "$command_path changed during setup."
        if [ "$previous" != "$dest/$program" ]; then
            ln -s "$dest/$program" "$work/blitz"
            mv -f "$work/blitz" "$command_path"
            printf 'Kept the previous release at %s.\n' "$old"
        fi
    fi
    if [ ! -e "$bin/bl" ] && [ ! -L "$bin/bl" ] && ! command -v bl >/dev/null 2>&1; then
        ln -s blitz "$bin/bl"
    fi
    printf 'Installed Blitz %s in %s.\n' "$version" "$dest"
    PATH="$bin:$PATH" "$command_path" setup app || fail "Desktop setup failed. Retry with ~/.local/bin/blitz setup app."
    case ":$PATH:" in
        *":$bin:"*) printf 'Run blitz to open the app.\n' ;;
        *) printf 'Run ~/.local/bin/blitz or add ~/.local/bin to your PATH.\n' ;;
    esac
}

main
