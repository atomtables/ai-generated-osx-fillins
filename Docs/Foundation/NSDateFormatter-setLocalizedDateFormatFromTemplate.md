# `NSDateFormatter -setLocalizedDateFormatFromTemplate:`

**Source:** The supplied OS X 10.10 SDK diff adds the method to
`Foundation.framework/Headers/NSDateFormatter.h`. Its header documents the
equivalent implementation using `dateFormatFromTemplate:options:locale:`.

**Implementation status:** Implemented in the
`NSDateFormatter (ATOSXFillins)` category in
`Sources/OSXFillins/ATNSDateFormatterCompatibility.m`.

**Behavior:** Sets the formatter's `dateFormat` to the result of
`+[NSDateFormatter dateFormatFromTemplate:options:locale:]`, passing options
`0` and the formatter's current locale. This preserves the locale-specific
ordering and punctuation provided by the 10.9 date-format generator.

**Tests:** `testLocalizedTemplateUsesFormatterLocale` compares the setter's
result with the documented 10.9 equivalent.

**Known gaps:** The template is not retained or reapplied when the formatter's
locale later changes, matching the 10.10 header's documented behavior.

**Mission summary:** Implement the 10.10 date-format convenience setter using
the exact Foundation operation documented as its equivalent.
