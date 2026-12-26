# `NSEdgeInsets`

**Source:** The supplied OS X 10.10 SDK diff adds the `NSEdgeInsets` structure,
`NSEdgeInsetsZero`, `NSEdgeInsetsMake`, and `NSEdgeInsetsEqual` to
`Foundation.framework/Headers/NSGeometry.h`.

**Implementation status:** The type, inline constructor, exported zero
constant, and equality function are supplied by
`Sources/OSXFillins/ATNSGeometryCompatibility.h` and
`Sources/OSXFillins/ATNSGeometryCompatibility.m`.

**Behavior:** The structure stores top, left, bottom, and right `CGFloat`
values. The constructor assigns those components in order, the zero constant
sets all components to zero, and equality compares each component.

**Tests:** `testEdgeInsetsZeroAndEquality` checks the zero value and component
comparison.

**Known gaps:** Equality uses exact floating-point equality, matching the
simple component-wise geometry helper contract; callers needing tolerance
should compare components with an application-specific epsilon.

**Mission summary:** Supply the 10.10 edge-insets C/Objective-C geometry
surface using a plain 10.9-compatible structure and component-wise operations.
