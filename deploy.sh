#!/bin/sh
# Builds Cobalt with WebBites, Grimmory and LibGen, each at the tip of
# `main` in its own repository next to this one, and installs it on the Kobo
# over Wi-Fi. Install Cobalt on the reader only this way: a package built
# anywhere else carries its own copy of every app and puts back old ones.
#
#   ./deploy.sh [DEVICE_IP]    (default 192.168.86.96)
#
# Only what is committed on each app's `main` is built. Exit Cobalt to the
# stock home screen on the reader first.
set -eu
cd "$(dirname "$0")"
device=${1:-192.168.86.96}

# The C compiler cc-rs looks for by default is not the one installed here.
export CC_armv7_unknown_linux_musleabihf="${CC_armv7_unknown_linux_musleabihf:-armv7-unknown-linux-musleabihf-gcc}"
export AR_armv7_unknown_linux_musleabihf="${AR_armv7_unknown_linux_musleabihf:-armv7-unknown-linux-musleabihf-ar}"

git -c protocol.file.allow=always submodule update --init --remote
git submodule status
cargo test -q -p kobo-webbites -p kobo-grimmory -p kobo-libgen -p kobo-policy
cargo run -q -p kobo-cli -- package
cargo run -q -p kobo-cli -- deploy --device "$device" --package target/KoboRoot.tgz
