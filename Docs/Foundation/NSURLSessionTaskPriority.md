# `NSURLSessionTaskPriorityDefault`, `Low`, and `High`

**Source:** The supplied OS X 10.10 SDK diff adds the three float constants to
`Foundation.framework/Headers/NSURLSession.h`.

**Implementation status:** Exported by `ATNSFoundationConstants.m` with values
`0.5`, `0.25`, and `0.75`, respectively.

**Behavior:** These constants provide the numeric priority values used by
newer URL session APIs. They do not implement `NSURLSessionTask.priority` or
change scheduling behavior of the 10.9 URL loading system.

**Tests:** `testURLSessionTaskPriorityConstants` verifies the three values.

**Known gaps:** Task priority behavior is not implemented because the 10.9
session scheduler has no equivalent public property.

**Mission summary:** Supply the constant symbols needed for task-priority
values while explicitly leaving scheduling semantics unsupported.
