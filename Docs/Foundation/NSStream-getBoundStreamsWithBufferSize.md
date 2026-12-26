# `NSStream +getBoundStreamsWithBufferSize:inputStream:outputStream:`

**Source:** The supplied OS X 10.10 SDK diff adds this method to
`Foundation.framework/Headers/NSStream.h`.

**Implementation status:** Implemented in the `NSStream (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSStreamCompatibility.m`.

**Behavior:** Creates a connected pair using Core Foundation's
`CFStreamCreateBoundPair`, available on 10.9, and transfers ownership of the
resulting streams to the caller. If an output pointer is `NULL`, the
corresponding Core Foundation stream is released.

**Tests:** `testBoundStreamsTransferData` opens both streams, writes a small
payload, and verifies that the input stream reads the same bytes.

**Known gaps:** Buffer-size conversion to `CFIndex` follows the 10.10
`NSUInteger` parameter. Values above `CFIndex`'s positive range are rejected
and logged; the API has no error parameter to return a more detailed failure.

**Mission summary:** Provide the 10.10 bound-stream convenience method using
the pre-existing Core Foundation stream-pair primitive.
