# `NSProcessInfo -isOperatingSystemAtLeastVersion:`

**Source:** The supplied `differences_between_osx10.9_and_osx10.10_system_library_frameworks.txt`,
`Foundation.framework/Headers/NSProcessInfo.h`. The 10.10 header marks this
selector as available from OS X 10.10 and accepts an `NSOperatingSystemVersion`
value.

**Implementation status:** Implemented in the `NSProcessInfo (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSProcessInfoCompatibility.m`.

**Behavior:** Compares the requested major, minor, and patch version
components, in order, against `-operatingSystemVersion`. That property uses
Gestalt selectors available on 10.9. If Gestalt reports an error, the property
logs it and returns a zeroed value; this method consequently returns `NO` for
normal OS version requirements.

**Tests:** `testCurrentVersionIsAtLeastItself` checks equality with the current
version. `testVersionComparisonUsesAllComponents` checks that a future major,
minor, and patch version are rejected.

**Known gaps:** This selector only answers version comparisons. It does not
provide the `operatingSystemVersion` string property or unrelated 10.10 APIs.

**Mission summary:** Supply the version-availability check used by newer
applications with an implementation grounded in 10.9 system version data.
