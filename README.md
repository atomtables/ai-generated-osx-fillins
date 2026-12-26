# OSXFillins

OSXFillins is an experimental compatibility dynamic library for applications
that use APIs introduced after OS X 10.9 Mavericks. It adds implementations
where a 10.9 API can support the same behavior; it does not provide no-op
stubs or claim complete Yosemite compatibility.

The current Foundation fill-ins include `NSProcessInfo` version and thermal
state selectors, `NSFileManager` file-relationship APIs, `NSString` substring
searches, `NSEdgeInsets`/`NSValue` support, and localized date-formatting
support, plus the diagnostic `NSOperation.name` property. Their behavior,
the hostname-based stream factory, known limitations, and current Swift/C
support status are in
[`Docs/Compatibility.md`](Docs/Compatibility.md).
The SDK-diff review is in [`Docs/SDKDiff.md`](Docs/SDKDiff.md), and
[`PROGRESS.md`](PROGRESS.md) tracks implementation stages and remaining work.

## Build and test

Open `OSXFillins.xcodeproj` in Xcode 5 and run the `OSXFillins` scheme. The
project uses the OS X 10.9 SDK and deployment target and includes an XCTest
logic-test target. This project requires macOS and Xcode; those Apple tools are
not available in the current Linux environment, so the project and tests still
need to be built and run on a Mac.

## Loading the library

For a compatible 10.9 process, load the matching-architecture library before
launching the application, for example:

```sh
DYLD_INSERT_LIBRARIES=/absolute/path/to/libOSXFillins.dylib /path/to/application
```

This is a development/testing mechanism, not a deployment solution for every
application. See the compatibility catalog for loader and runtime limitations.
