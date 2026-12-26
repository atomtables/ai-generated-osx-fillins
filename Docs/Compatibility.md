# Compatibility catalog

This document records the APIs supplied by OSXFillins and the known gaps. It is
deliberately an implementation inventory, not a claim that every OS X 10.10 API
has been catalogued.

## Foundation

The SDK diff includes changes to `NSProcessInfo.h` under
`Foundation.framework/Headers`. The two 10.10 version-query declarations are
documented separately in
[`Foundation/NSProcessInfo-operatingSystemVersion.md`](Foundation/NSProcessInfo-operatingSystemVersion.md)
and
[`Foundation/NSProcessInfo-isOperatingSystemAtLeastVersion.md`](Foundation/NSProcessInfo-isOperatingSystemAtLeastVersion.md).

### `NSProcessInfo -isOperatingSystemAtLeastVersion:`

**10.10 availability:** Introduced in OS X 10.10. The method answers whether
the running operating system is at least the supplied major, minor, and patch
version.

**10.9 implementation:** The `NSProcessInfo (ATOSXFillins)` category reads the
version using the 10.9-available Gestalt selectors and compares the components
in order. If version retrieval fails, it logs the Gestalt error and does not
claim that the requested version is supported.

**Known gaps:** The related `operatingSystemVersion` property and other APIs
introduced in 10.10 are not implemented by this category. Gestalt is deprecated
by newer SDKs; this implementation intentionally targets the 10.9 runtime.

**Mission summary:** This category supplies the 10.10 availability-check
selector on Mavericks without altering other `NSProcessInfo` behavior.

### `NSProcessInfo -operatingSystemVersion`

**10.10 availability:** The SDK diff marks the `NSOperatingSystemVersion`
property as available in OS X 10.10.

**10.9 implementation:** The category constructs and returns the version
structure from Gestalt's major, minor, and patch selectors. On retrieval error,
it logs the error and returns zeroed components; callers that need to make
availability decisions should use `-isOperatingSystemAtLeastVersion:` so a
retrieval failure cannot be mistaken for a successful version check.

**Mission summary:** This category supplies the 10.10 version property using
the system-version API already present on Mavericks.

## C and non-Objective-C APIs

No 10.10-only C functions are implemented yet. The first implementation uses
the older Gestalt C API that is already present on the 10.9 system.

**Mission summary:** This section tracks non-Objective-C compatibility work;
its current scope is documentation only.

## Swift

No Swift runtime or standard-library compatibility is provided. Swift was
introduced alongside OS X 10.9, but Swift 1 binaries are not made compatible
with the 10.9 runtime by adding Objective-C selectors. Applications that need
newer Swift runtime symbols or incompatible runtime behavior require separate,
runtime-specific investigation.

**Mission summary:** This section records the current absence of Swift runtime
support and prevents an Objective-C shim from being mistaken for a Swift
compatibility solution.

## Tests

`ATNSProcessInfoCompatibilityTests` verifies the method against the host OS
version and confirms that higher major, minor, and patch requests are rejected.
The tests require XCTest and must be run on macOS with the project’s Xcode 5
toolchain.

**Mission summary:** This test class checks the functional version-comparison
contract against the operating system rather than relying on hard-coded
Mavericks version numbers.

## General limitations

The library can only fill selectors after it has been loaded into the process.
The executable and library must have a matching architecture. For development
and testing on 10.9, a caller can load the dylib with `DYLD_INSERT_LIBRARIES`;
this does not make the library a universal installer, bypass loader restrictions,
or repair missing symbols required before library initialization. Apps also
remain subject to all other 10.10 API, data-format, and runtime dependencies.

**Mission summary:** This section defines the loader and compatibility boundary
for the current proof of concept.

## References

- [Apple Foundation `ProcessInfo` documentation](https://developer.apple.com/documentation/foundation/processinfo)
- [Apple `operatingSystemVersion` documentation](https://developer.apple.com/documentation/foundation/processinfo/operatingsystemversion), which lists macOS 10.10 as its introduction.
- [Apple `isOperatingSystemAtLeastVersion:` documentation](https://developer.apple.com/documentation/foundation/processinfo/isoperatingsystematleastversion(_:)).
- [Swift.org: ABI Stability and More](https://www.swift.org/blog/abi-stability-and-more/), describing Swift 5 ABI stability and its relevance to Apple operating systems. Swift 1 predates that guarantee.
