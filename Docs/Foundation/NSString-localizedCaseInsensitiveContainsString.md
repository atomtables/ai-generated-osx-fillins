# `NSString -localizedCaseInsensitiveContainsString:`

**Source:** The supplied OS X 10.10 SDK diff adds this selector to
`Foundation.framework/Headers/NSString.h`.

**Implementation status:** Implemented in the `NSString (ATOSXFillins)`
category in `Sources/OSXFillins/ATNSStringCompatibility.m`.

**Behavior:** Uses the 10.9 `rangeOfString:options:range:locale:` method with
`NSCaseInsensitiveSearch` and the current locale, then returns whether a match
was found. This follows the SDK's description: case-insensitive matching with
the current locale taken into account.

**Tests:** `testLocalizedCaseInsensitiveContainsStringUsesCurrentLocale`
checks a case-insensitive match and an unrelated string.

**Known gaps:** Locale-specific edge cases have not been exercised on OS X
10.9; callers requiring custom locale behavior should use
`rangeOfString:options:range:locale:` directly.

**Mission summary:** Provide the localized case-insensitive substring
predicate through a 10.9 Foundation search selector.
