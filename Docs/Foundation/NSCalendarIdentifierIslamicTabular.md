# `NSCalendarIdentifierIslamicTabular`

**Source:** The supplied OS X 10.10 SDK diff adds this exported constant to
`Foundation.framework/Headers/NSCalendar.h`.

**Implementation status:** Exported by `ATNSFoundationConstants.m` with the
Foundation calendar identifier string `islamic-tbla`.

**Behavior:** Consumers can use the identifier when creating an `NSCalendar`.
The constant supplies the identifier value; whether the 10.9 calendar engine
supports all tabular-calendar behavior remains the responsibility of that
engine.

**Tests:** `testIslamicCalendarIdentifiers` checks the exported value.

**Known gaps:** The constant does not backport changes to ICU calendar
calculations.

**Mission summary:** Resolve the new calendar identifier symbol while
preserving the calendar identifier expected by Foundation.
