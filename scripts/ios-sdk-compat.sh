# SPDX-License-Identifier: GPL-3.0-or-later
#
# Prepares a minimal fallback include directory from the MacOSX SDK for headers
# that iPhoneOS 27 ships directly in iPhoneOS.sdk but iPhoneOS 26.x (Xcode 26.x)
# only provides in MacOSX.sdk. Existing iPhoneOS headers are never shadowed.
#
# Sets:
#   IOS_COMPAT_INC    path to build/ios-compat-inc (empty if no fallback needed)
#   IOS_COMPAT_PREFIX path to a prefix header lifting API_UNAVAILABLE (empty if unneeded)

ios_compat_link_missing() {
    _src=$1
    _ios=$2
    _dst=$3
    [ -d "$_src" ] || return 0
    for _f in "$_src"/*.h; do
        [ -e "$_f" ] || continue
        _base=$(basename "$_f")
        [ ! -e "$_ios/$_base" ] || continue
        mkdir -p "$_dst"
        ln -sf "$_f" "$_dst/$_base"
        IOS_COMPAT_NEEDED=1
    done
}

IOS_COMPAT_INC=""
IOS_COMPAT_PREFIX=""
IOS_COMPAT_NEEDED=0
_IOS_SDK=$(xcrun --sdk iphoneos --show-sdk-path)
_MAC_SDK=$(xcrun --sdk macosx --show-sdk-path)
_COMPAT_DIR="build/ios-compat-inc"

if [ ! -f "$_IOS_SDK/System/Library/Frameworks/CoreAudio.framework/Headers/AudioServerPlugIn.h" ]; then
    ios_compat_link_missing \
        "$_MAC_SDK/System/Library/Frameworks/CoreAudio.framework/Headers" \
        "$_IOS_SDK/System/Library/Frameworks/CoreAudio.framework/Headers" \
        "$_COMPAT_DIR/CoreAudio"
fi

if [ ! -f "$_IOS_SDK/System/Library/Frameworks/CoreFoundation.framework/Headers/CFPlugInCOM.h" ]; then
    for _h in CFPlugInCOM.h CFPlugIn.h; do
        if [ -f "$_MAC_SDK/System/Library/Frameworks/CoreFoundation.framework/Headers/$_h" ] && \
           [ ! -f "$_IOS_SDK/System/Library/Frameworks/CoreFoundation.framework/Headers/$_h" ]; then
            mkdir -p "$_COMPAT_DIR/CoreFoundation"
            ln -sf "$_MAC_SDK/System/Library/Frameworks/CoreFoundation.framework/Headers/$_h" \
                "$_COMPAT_DIR/CoreFoundation/$_h"
            IOS_COMPAT_NEEDED=1
        fi
    done
fi

if [ ! -f "$_IOS_SDK/usr/include/net/route.h" ]; then
    ios_compat_link_missing \
        "$_MAC_SDK/usr/include/net" \
        "$_IOS_SDK/usr/include/net" \
        "$_COMPAT_DIR/net"
fi

if [ ! -f "$_IOS_SDK/System/Library/Frameworks/SystemConfiguration.framework/Headers/SCDynamicStore.h" ]; then
    ios_compat_link_missing \
        "$_MAC_SDK/System/Library/Frameworks/SystemConfiguration.framework/Headers" \
        "$_IOS_SDK/System/Library/Frameworks/SystemConfiguration.framework/Headers" \
        "$_COMPAT_DIR/SystemConfiguration"
fi

if [ ! -f "$_IOS_SDK/usr/include/xpc/xpc.h" ]; then
    ios_compat_link_missing \
        "$_MAC_SDK/usr/include/xpc" \
        "$_IOS_SDK/usr/include/xpc" \
        "$_COMPAT_DIR/xpc"
fi

if [ ! -f "$_IOS_SDK/System/Library/Frameworks/IOKit.framework/Headers/IOKitLib.h" ]; then
    ios_compat_link_missing \
        "$_MAC_SDK/System/Library/Frameworks/IOKit.framework/Headers" \
        "$_IOS_SDK/System/Library/Frameworks/IOKit.framework/Headers" \
        "$_COMPAT_DIR/IOKit"
fi

if [ "$IOS_COMPAT_NEEDED" = 1 ]; then
    IOS_COMPAT_INC="$_COMPAT_DIR"
    IOS_COMPAT_PREFIX="$_COMPAT_DIR/ios_unavail_compat.h"
    cat > "$IOS_COMPAT_PREFIX" <<'EOF'
#include <Availability.h>
#include <os/availability.h>
#undef API_UNAVAILABLE
#undef __API_UNAVAILABLE
#define API_UNAVAILABLE(...)
#define __API_UNAVAILABLE(...)
EOF
fi
