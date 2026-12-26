# `NSValue -valueWithEdgeInsets:` and `-edgeInsetsValue`

**Source:** The supplied OS X 10.10 SDK diff adds these methods to
`Foundation.framework/Headers/NSGeometry.h`.

**Implementation status:** Implemented by the `NSValue (ATOSXFillinsEdgeInsets)`
category in `Sources/OSXFillins/ATNSGeometryCompatibility.m`.

**Behavior:** The constructor stores the struct using its Objective-C type
encoding. The getter verifies the stored type encoding before copying the
value; a value containing a different type raises `NSInvalidArgumentException`
instead of copying incompatible bytes.

**Tests:** `testNSValueEdgeInsetsRoundTrip` checks that all edge components
survive boxing and unboxing.

**Known gaps:** The implementation expects the exact `NSEdgeInsets` type
encoding from this compatibility header.

**Mission summary:** Add safe `NSValue` boxing and unboxing for the 10.10 edge
insets structure.
