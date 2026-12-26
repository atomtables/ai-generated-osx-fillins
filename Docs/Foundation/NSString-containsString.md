# `NSString -containsString:`

**Source:** The supplied OS X 10.10 SDK diff adds this selector to
`Foundation.framework/Headers/NSString.h`.

**Implementation status:** Implemented in the `NSString (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSStringCompatibility.m`.

**Behavior:** Calls the 10.9 `rangeOfString:` method with no search options and
returns whether the result location differs from `NSNotFound`. This is the
case-sensitive, non-literal search specified in the 10.10 SDK header.

**Tests:** `testContainsStringUsesCaseSensitiveSearch` verifies both a match
and a case-sensitive non-match.

**Known gaps:** None known for the documented Foundation search semantics.

**Mission summary:** Supply the common 10.10 substring predicate using the
existing 10.9 string-search implementation.
