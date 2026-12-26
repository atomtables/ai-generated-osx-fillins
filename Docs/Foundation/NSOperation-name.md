# `NSOperation -name`

**Source:** The supplied OS X 10.10 SDK diff adds the copied `name` property
to `Foundation.framework/Headers/NSOperation.h`.

**Implementation status:** Implemented by the `NSOperation (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSOperationCompatibility.m`.

**Behavior:** Stores the copied name using Objective-C associated objects.
The associated-object copy policy also synchronizes access, and assigning
`nil` clears the value. The property is diagnostic metadata and does not change
the operation's execution behavior.

**Tests:** `testNameCopiesValueAndCanBeCleared` verifies copy semantics and
clearing the property.

**Known gaps:** The value is maintained in process-local associated storage
and is not serialized.

**Mission summary:** Supply the 10.10 operation name property without changing
the operation queue's scheduling or execution behavior.
