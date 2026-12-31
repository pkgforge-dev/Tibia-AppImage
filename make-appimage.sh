#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=latest
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export DESKTOP=/usr/share/applications/tibia.desktop
export DEPLOY_QT=0
export DEPLOY_OPENGL=1
export DEPLOY_VULKAN=1
export ANYLINUX_INTERCEPT_EXECVE_PATHS='${XDG_DATA_HOME:-$HOME/.local/share}'

# Deploy dependencies
quick-sharun ./AppDir/bin/Tibia /usr/lib/libnss3.so /usr/lib/libsmime3.so /usr/lib/libasound.so* /usr/bin/env
# this app has problems with other locales breaking physics
echo 'LC_ALL=C.UTF-8' >> ./AppDir/.env

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
