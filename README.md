# FnMacAudioCompat-Fix

Microphone compatibility fix for FnMacAssistant.

## Contents

- `FnMacAudioCompat-Fix.dylib` — compiled ARM64 macOS dynamic library.
- `Sources/AudioCompat.m` — microphone-safe AVAudioSession adapter.
- `Sources/MovieCompat.m` — original movie compatibility implementation.
- `Sources/ProcessScope.m` and `.h` — process compatibility support.

## What it changes

The AudioCompat hooks now pass AVAudioSession arguments through unchanged.
The forced Playback category and activation have been disabled.

This is intended to prevent the compatibility layer from overriding
Fortnite's own audio-session configuration and interfering with microphone
capture.

## Installation

1. Download `FnMacAudioCompat-Fix.dylib` from this repository.
2. Open FnMacAssistant.
3. Use its custom dylib import mechanism, if available in your version.
4. Import the downloaded dylib as a custom compatibility library.
5. Apply the custom dylib using FnMacAssistant's normal installation flow.
6. Restart Fortnite and test microphone capture.

Do not replace FnMacAssistant's bundled files manually.

The exact import workflow depends on the FnMacAssistant version.
This project does not modify or redistribute FnMacAssistant itself.

## Compatibility

- macOS ARM64
- Built against the macOS SDK
- Intended for FnMacAssistant's Fortnite compatibility workflow

Compatibility with other versions and configurations is not guaranteed.
Test microphone input after installation.

## Build

Requires Xcode Command Line Tools.

```bash
SRC="$PWD/Sources"
SDK="$(xcrun --sdk macosx --show-sdk-path)"

clang -dynamiclib \
  -arch arm64 \
  -isysroot "$SDK" \
  -mmacosx-version-min=13.0 \
  -fobjc-arc -fblocks \
  -I "$SRC" \
  -framework Foundation \
  -install_name @rpath/FnMacAudioCompat.dylib \
  "$SRC/AudioCompat.m" \
  "$SRC/MovieCompat.m" \
  "$SRC/ProcessScope.m" \
  -o FnMacAudioCompat-Fix.dylib
```

## Integrity

See the SHA-256 checksum below for the published binary.

```text
SHA-256: bbc727377a8f7fc21bc137ece33c153f79775376068430cf0d384636015727c5
```
