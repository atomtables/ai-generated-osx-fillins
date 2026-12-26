# `NSProcessInfo -thermalState`

**Source:** The supplied OS X 10.10 SDK diff adds the
`NSProcessInfoThermalState` enum and `thermalState` property to
`Foundation.framework/Headers/NSProcessInfo.h`, marked available in OS X
10.10.3.

**Implementation status:** Implemented by the
`NSProcessInfo (ATOSXFillins)` category in
`Sources/OSXFillins/ATNSProcessInfoCompatibility.m`.

**Behavior:** On 10.9, the getter returns
`NSProcessInfoThermalStateNominal`. The 10.10 SDK documentation specifies that
unknown or unsupported thermal state must be reported as nominal. Mavericks
does not expose the newer thermal-state reporting interface, so this fill-in
does not claim to distinguish fair, serious, or critical system states.

**Tests:** `testUnsupportedThermalStateIsNominal` checks the unsupported-system
behavior.

**Known gaps:** No thermal monitoring is performed. If a future implementation
can reliably query hardware thermal state on Mavericks, it can replace the
nominal-only behavior and post the change notification when the value changes.

**Mission summary:** Supply a documented thermal-state result on unsupported
systems without guessing hardware status or returning a false critical state.
