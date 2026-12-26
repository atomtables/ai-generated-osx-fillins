# `NSCalendarIdentifierIslamicUmmAlQura`

**Source:** The supplied OS X 10.10 SDK diff adds this exported constant to
`Foundation.framework/Headers/NSCalendar.h`.

**Implementation status:** Exported by `ATNSFoundationConstants.m` with the
Foundation calendar identifier string `islamic-umalqura`.

**Behavior:** Consumers can pass the identifier to `NSCalendar`. This
compatibility constant does not replace the 10.9 calendar engine or promise
that it can calculate the Umm al-Qura calendar.

**Tests:** `testIslamicCalendarIdentifiers` checks the exported value.

**Known gaps:** Calendar calculations still depend on the versions of ICU and
Foundation present on the 10.9 system.

**Mission summary:** Resolve the 10.10 calendar identifier symbol without
claiming that its computation engine has also been backported.
