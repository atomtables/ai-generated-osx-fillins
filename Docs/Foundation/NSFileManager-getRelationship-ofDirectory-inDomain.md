# `NSFileManager -getRelationship:ofDirectory:inDomain:toItemAtURL:error:`

**Source:** The supplied OS X 10.10 SDK diff adds this method to
`Foundation.framework/Headers/NSFileManager.h`. The SDK describes it as a
search-path-directory variant of the URL-based relationship method.

**Implementation status:** Implemented by the `NSFileManager (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSFileManagerCompatibility.m`.

**Behavior:** Resolves the requested directory with the 10.9
`URLForDirectory:inDomain:appropriateForURL:create:error:` method, without
creating a directory, then delegates to the URL-based relationship method.
Resolution and item lookup errors are propagated to the caller.

**Tests:** `testSearchPathRelationshipResolvesDirectory` verifies that a
standard user-domain search path resolves and reports an unrelated temporary
directory.

**Known gaps:** Exact automatic domain selection with a zero domain mask is
delegated to the 10.9 `URLForDirectory:` implementation and has not been
validated on Mavericks.

**Mission summary:** Fill in the search-path overload by reusing the existing
10.9 search-path URL resolver and the separately tested relationship logic.
