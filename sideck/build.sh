#!/bin/zsh
# Builds the part of FFmpeg that SiDeck uses, from the unmodified sources of this repository: the ASF demuxer and the
# Windows Media video and audio decoders, as shared libraries (LGPL 2.1 or later; no GPL, version 3 or nonfree parts),
# which anyone may rebuild and put in place of the ones SiDeck carries.
#   sideck/build.sh <output folder>     libavutil, libavcodec, libavformat (.dylib), their headers, the licence and
#                                       the configuration used
set -e
HERE=${0:A:h:h}
OUT=${1:?usage: sideck/build.sh <output folder>}
mkdir -p "$OUT/obj"
OUT=${OUT:A}
MIN=${MACOSX_DEPLOYMENT_TARGET:-26.5}
CONFIG=(
  --prefix="$OUT" --install-name-dir=@rpath --cc="xcrun clang" --arch=arm64
  --extra-cflags="-mmacosx-version-min=$MIN" --extra-ldflags="-mmacosx-version-min=$MIN -Wl,-rpath,@loader_path"
  --enable-shared --disable-static --disable-autodetect --disable-everything --disable-programs --disable-doc
  --disable-network --disable-avdevice --disable-avfilter --disable-swscale --disable-swresample --disable-debug
  --enable-pthreads --enable-demuxer=asf --enable-parser=vc1
  --enable-decoder=wmv1,wmv2,wmv3,vc1,wmav1,wmav2,wmapro,wmalossless
)
cd "$OUT/obj"
if [[ ! -f ffbuild/config.mak || "$(cat sideck-config 2>/dev/null)" != "$CONFIG" ]]; then
  "$HERE/configure" $CONFIG
  print -r -- "$CONFIG" > sideck-config
fi
grep -q '^#define CONFIG_GPL 0' config.h && grep -q '^#define CONFIG_NONFREE 0' config.h && grep -q '^#define CONFIG_VERSION3 0' config.h
make -j${SIDECK_JOBS:-4}
make install
cp "$HERE/COPYING.LGPLv2.1" "$OUT/"
