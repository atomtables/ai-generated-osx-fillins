# `NSProcessInfoThermalStateDidChangeNotification`

**Source:** The supplied OS X 10.10 SDK diff adds this Foundation constant to
`NSProcessInfo.h`; the declaration is marked available in OS X 10.10.3.

**Implementation status:** The constant is exported by
`Sources/OSXFillins/ATNSProcessInfoCompatibility.m`.

**Behavior:** The symbol uses the notification name specified by the SDK.
OS X 10.9 does not expose a thermal-state source for this shim to monitor, and
the paired `thermalState` implementation remains nominal, so this library does
not post change notifications.

**Tests:** `testUnsupportedThermalStateIsNominal` verifies that the exported
notification name is present.

**Known gaps:** Consumers can register with the constant, but no notification
is sent unless thermal-state monitoring is implemented in a future change.

**Mission summary:** Provide the 10.10.3 notification symbol while documenting
that notification delivery depends on unsupported thermal monitoring.
