#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later

set -eu
cd "$(dirname "$0")/.."
O=build/guest-dns
mkdir -p "$O"
. scripts/ios-sdk-compat.sh
# shellcheck disable=SC2086
xcrun -sdk iphoneos clang -arch arm64e -miphoneos-version-min="${IOS_MIN:-27.0}" -O1 -Wall -fblocks \
  ${IOS_COMPAT_INC:+-I"$IOS_COMPAT_INC"} ${IOS_COMPAT_PREFIX:+-include "$IOS_COMPAT_PREFIX"} \
  -framework CoreFoundation -framework SystemConfiguration \
  guest/dns/idroid-dns.c -o "$O/idroid-dns"
# Its entitlement lets it publish en0's service to configd as mobile (guest/dns/idroid-dns.c).
codesign -f -s - --entitlements guest/dns/idroid-dns.entitlements "$O/idroid-dns"
