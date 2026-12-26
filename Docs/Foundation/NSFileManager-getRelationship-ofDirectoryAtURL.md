# `NSFileManager -getRelationship:ofDirectoryAtURL:toItemAtURL:error:`

**Source:** The supplied OS X 10.10 SDK diff adds this method to
`Foundation.framework/Headers/NSFileManager.h`.

**Implementation status:** Implemented by the `NSFileManager (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSFileManagerCompatibility.m`.

**Behavior:** Validates the directory URL, compares file-system resource and
volume identifiers, and walks parent URLs from the item toward the root.
Returns `NSURLRelationshipSame` for identical items,
`NSURLRelationshipContains` when the directory is an ancestor, and
`NSURLRelationshipOther` when neither is true or the first URL is not a
directory. Resource lookup failures return `NO` and propagate the underlying
error.

**Tests:** `ATNSFileManagerCompatibilityTests` covers same, contained,
unrelated, and non-directory cases using temporary file-system items.

**Known gaps:** Non-file URLs and file systems that do not provide resource or
volume identifiers are unsupported and report an error.

**Mission summary:** Recreate the SDK-documented relationship behavior with
10.9 URL resource-value APIs.
