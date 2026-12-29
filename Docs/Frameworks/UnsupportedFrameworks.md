# Unsupported OS X 10.10 Frameworks & Subsystems

The frameworks and subsystems below rely on OS X 10.10 kernel extensions,
system daemons, hardware drivers, or deep private framework rewrites that do
not exist on OS X 10.9 Mavericks. OSXFillins intentionally does **not** ship
fake-success stubs for these APIs.

## `CloudKit` (32 headers, 377 symbols)
Requires the `cloudd` daemon, iCloud Drive container entitlements, APNs push
plumbing, and Apple server-side CloudKit APIs absent in 10.9.

**Mission summary:** CloudKit cannot function without Yosemite's `cloudd`
infrastructure and is documented as unsupported on Mavericks.

## `Hypervisor` (6 headers, 41 symbols)
Requires OS X 10.10 XNU kernel VMX/EPT support (`hv_support.h`) and MIG traps
absent from the Mavericks kernel.

**Mission summary:** Hardware virtualization requires kernel support that does
not exist on OS X 10.9.

## `vmnet` (1 header, 11 symbols)
Requires the 10.10 kernel virtual network interface driver, entitlements, and
daemon support absent in 10.9.

**Mission summary:** `vmnet` is kernel-bound and out of scope for userspace
compatibility libraries.

## `CryptoTokenKit` (4 headers, 69 symbols)
Requires `com.apple.ctkd` and PlugInKit smart-card token slot daemons
introduced in OS X 10.10.

**Mission summary:** Smart-card token daemons introduced in Yosemite cannot be
emulated by a compatibility dylib on Mavericks.

## `FinderSync` (1 header, 4 symbols)
Requires Yosemite's `Finder.app` PlugInKit extension host and IPC protocol.

**Mission summary:** Finder extensions require Yosemite's Finder binary and
remain unsupported on 10.9.

## `MultipeerConnectivity` (8 headers, 15 symbols)
Depends on 10.10 AWDL (Apple Wireless Direct Link), Bluetooth LE peer-to-peer
transport, and `sharingd`/`mDNSResponder` Continuity support.

**Mission summary:** Peer-to-peer Continuity transport is absent from OS X 10.9
and therefore unsupported.

## `WebKit2` (`WKWebView`, 21 headers, 1,325+ symbols)
Runs out-of-process `com.apple.WebKit.WebContent` and `Networking` XPC services
built on 10.10 WebKit2/WebCore. It cannot be emulated faithfully in-process
with legacy `WebView`.

**Mission summary:** `WKWebView` requires the Yosemite WebKit2 multi-process
runtime and is intentionally not faked.

## `GameKit` (9 new headers, major ABI restructuring)
Depends on 10.10 `gamed`, iCloud `GKSavedGame` sync, and Apple Game Center
server protocols.

**Mission summary:** GameKit's Yosemite networking and saved-game services
cannot be reproduced locally on OS X 10.9.

## `AVAudioEngine` & CoreMedia Sample Cursors
26+ new `AVAudio*` headers, `AVMovie`, and `AVSampleBufferGenerator`/`Cursor`
depend on deep 10.10 CoreAudio/AudioToolbox/Fig internals (`CoreMedia` +595
symbols, `MediaToolbox` +762 symbols).

**Mission summary:** New Yosemite audio-graph and media-editing engines remain
outside the practical boundary of Mavericks compatibility shims.

## Handoff / Continuity (`useractivityd`) & XNU Kernel Syscalls 456–489
Mach vouchers, task coalitions, SFI (Selective Forced Idle), CSR/SIP, guarded
protected I/O, `necp_match_policy`, `recvmsg_x`/`sendmsg_x`, and `launchd2`
Duet `xpc_activity` SPIs all require the 10.10 XNU kernel or `launchd`.

**Mission summary:** Kernel- and `launchd2`-exclusive features are recorded
transparently here so users and app maintainers know the exact compatibility
boundary.
