# Foundation and AppKit Objective-C implementation batch

## `NSOperation`

The `name` and quality-of-service properties are implemented with copied or
retained in-process associated storage. `underlyingQueue` stores the supplied
dispatch queue. These properties provide source compatibility and metadata;
10.9 does not guarantee 10.10 scheduler enforcement.

## Formatters

`NSLengthFormatter`, `NSMassFormatter`, and `NSEnergyFormatter` provide
basic unit-style formatting and 10.10 selector compatibility. Unit conversion
and locale behavior are intentionally limited to verifiable Foundation and
numeric formatting primitives.

## NSURL session and cache

Task overloads for credential storage, cache storage/retrieval, and protocol
construction adapt to existing 10.9 request/storage APIs. Cache eviction by
date is the only public-cache operation available here and cannot be
precisely reconstructed; the implementation removes all cached responses
rather than falsely claiming date-range support.

## NSURL alias and promised items

Alias resolution uses 10.9 bookmark resolution and symlink fallback. Promised
item methods use local file reachability/resource values; they do not
implement iCloud promise semantics.

## `NSFileVersion`

Nonlocal completion adaptation delegates to 10.9 `otherVersionsOfItemAtURL`.
The local-contents and thumbnail properties provide conservative fallback
values until 10.9-native data can be queried.

## AppKit

Constraint activation/deactivation adds or removes constraints from views;
label colors map to existing control-text and disabled-text colors; gesture
recognizers are retained in associated storage; view controllers gain child,
presentation, and dismissal behavior through subviews; window content view
controllers establish a 10.9 view relationship; outline and workspace
adapters reuse existing data sources and launch APIs.

**Mission summary:** This batch supplies source-compatible selectors and
constants using Mavericks primitives. It explicitly records scheduler,
cache, iCloud, and UI behavior that 10.9 cannot reproduce exactly instead of
returning success-shaped stubs.
