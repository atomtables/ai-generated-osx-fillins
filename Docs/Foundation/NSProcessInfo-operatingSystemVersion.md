# `NSProcessInfo -operatingSystemVersion`

**Source:** The supplied `differences_between_osx10.9_and_osx10.10_system_library_frameworks.txt`,
`Foundation.framework/Headers/NSProcessInfo.h`. The 10.10 header declares
`NSOperatingSystemVersion` and marks `operatingSystemVersion` available from
OS X 10.10.

**Implementation status:** Implemented in the `NSProcessInfo (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSProcessInfoCompatibility.m`.

**Behavior:** Reads major, minor, and patch version components through the
Gestalt selectors available on OS X 10.9, then returns them in the
`NSOperatingSystemVersion` structure. If Gestalt returns an error, it logs
that error and returns a structure with all components set to zero. The
comparison method is the safer API when a Boolean compatibility decision is
needed, since it returns `NO` if version lookup fails.

**Tests:** `testCurrentVersionIsAtLeastItself` compares each returned component
against the 10.9 Gestalt result.

**Known gaps:** The related localized `operatingSystemVersionString` property
appears in the 10.10 SDK header diff but is not implemented here. The property
also does not supply thermal-state APIs, which are marked for 10.10.3 in the
SDK diff.

**Mission summary:** Provide the structured operating-system version selector
introduced in 10.10 by querying the equivalent version data available on 10.9.
