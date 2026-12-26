# `NSStream +getStreamsToHostWithName:port:inputStream:outputStream:`

**Source:** The supplied OS X 10.10 SDK diff adds this class method to
`Foundation.framework/Headers/NSStream.h`. The same header retains the
`NSHost`-based stream factory on macOS and marks it deprecated in 10.10.

**Implementation status:** Implemented by the `NSStream (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSStreamCompatibility.m`.

**Behavior:** Resolves the hostname with the 10.9 `NSHost hostWithName:` API
and delegates stream construction to the existing
`getStreamsToHost:port:inputStream:outputStream:` method. If the host cannot be
resolved, any supplied output pointers are set to `nil`.

**Tests:** `testCreatesStreamsForLoopbackHost` checks stream creation for the
numeric loopback address without opening a network connection.

**Known gaps:** DNS resolution and stream construction inherit the behavior of
the 10.9 `NSHost` and `NSStream` implementations. The separate bound-stream
pair method is documented in
[`NSStream-getBoundStreamsWithBufferSize.md`](NSStream-getBoundStreamsWithBufferSize.md).

**Mission summary:** Implement the hostname convenience method by adapting to
the 10.9 stream factory that the 10.10 SDK itself deprecates in favor of it.
