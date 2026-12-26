# `NSURLRelationship`

**Source:** The supplied OS X 10.10 SDK diff adds the `NSURLRelationship` enum
to `Foundation.framework/Headers/NSFileManager.h`, available from OS X 10.10.
Its values are `NSURLRelationshipContains`, `NSURLRelationshipSame`, and
`NSURLRelationshipOther`.

**Implementation status:** Defined in
`Sources/OSXFillins/ATNSFileManagerCompatibility.h` for the 10.9 SDK build.

**Behavior:** The values match the 10.10 SDK declaration. The corresponding
`NSFileManager` methods return `Same` for the same file-system item, `Contains`
when the directory is an ancestor of the item, and `Other` otherwise.

**Known gaps:** Relationship resolution requires file URLs and file-system
resource identifiers; unsupported URLs or resource lookup failures return
`NO` and an error.

**Mission summary:** Supply the enum required to call the two 10.10
`NSFileManager` relationship selectors.
