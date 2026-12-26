# Compatibility catalog

This document records the APIs supplied by OSXFillins and the known gaps. It is
deliberately an implementation inventory, not a claim that every OS X 10.10 API
has been catalogued.

## Foundation

The SDK diff includes changes to `NSProcessInfo.h` under
`Foundation.framework/Headers`. The two 10.10 version-query declarations are
documented separately in
[`Foundation/NSProcessInfo-operatingSystemVersion.md`](Foundation/NSProcessInfo-operatingSystemVersion.md)
and
[`Foundation/NSProcessInfo-isOperatingSystemAtLeastVersion.md`](Foundation/NSProcessInfo-isOperatingSystemAtLeastVersion.md).
The diff also identifies the thermal-state enum, property, and notification
constant introduced in 10.10.3. The property returns nominal on 10.9, as the
10.10 declaration specifies for unknown or unsupported thermal state. The
notification symbol is defined, but no change events are posted without a
thermal-state monitor.

### `NSProcessInfo -isOperatingSystemAtLeastVersion:`

**10.10 availability:** Introduced in OS X 10.10. The method answers whether
the running operating system is at least the supplied major, minor, and patch
version.

**10.9 implementation:** The `NSProcessInfo (ATOSXFillins)` category reads the
version using the 10.9-available Gestalt selectors and compares the components
in order. If version retrieval fails, it logs the Gestalt error and does not
claim that the requested version is supported.

**Known gaps:** This implementation only supplies version queries. Other
10.10 Foundation APIs are tracked separately. Gestalt is deprecated by newer
SDKs; this implementation intentionally targets the 10.9 runtime.

**Mission summary:** This category supplies the 10.10 availability-check
selector on Mavericks without altering other `NSProcessInfo` behavior.

### `NSProcessInfo -operatingSystemVersion`

**10.10 availability:** The SDK diff marks the `NSOperatingSystemVersion`
property as available in OS X 10.10.

**10.9 implementation:** The category constructs and returns the version
structure from Gestalt's major, minor, and patch selectors. On retrieval error,
it logs the error and returns zeroed components; callers that need to make
availability decisions should use `-isOperatingSystemAtLeastVersion:` so a
retrieval failure cannot be mistaken for a successful version check.

**Mission summary:** This category supplies the 10.10 version property using
the system-version API already present on Mavericks.

### `NSProcessInfo -thermalState`

The 10.10.3 thermal-state enum and property are added. Because 10.9 does not
provide a compatible thermal-state source and the SDK specifies nominal for
unknown or unsupported state, the property returns
`NSProcessInfoThermalStateNominal`. See
[`Foundation/NSProcessInfo-thermalState.md`](Foundation/NSProcessInfo-thermalState.md).

**Mission summary:** Return the defined unsupported-system thermal state
without fabricating thermal measurements.

### `NSProcessInfoThermalStateDidChangeNotification`

The notification constant is exported, but thermal-state change notifications
are not posted because this implementation does not monitor thermal state. See
[`Foundation/NSProcessInfoThermalStateDidChangeNotification.md`](Foundation/NSProcessInfoThermalStateDidChangeNotification.md).

**Mission summary:** Provide the notification symbol while explicitly marking
delivery as unsupported.

### `NSURLRelationship` and `NSFileManager` relationship selectors

The 10.10 SDK diff adds `NSURLRelationship` and two
`NSFileManager -getRelationship:` selectors. The enum and both selectors are
implemented using file resource and volume identifiers available on 10.9. See
[`Foundation/NSURLRelationship.md`](Foundation/NSURLRelationship.md),
[`Foundation/NSFileManager-getRelationship-ofDirectoryAtURL.md`](Foundation/NSFileManager-getRelationship-ofDirectoryAtURL.md),
and
[`Foundation/NSFileManager-getRelationship-ofDirectory-inDomain.md`](Foundation/NSFileManager-getRelationship-ofDirectory-inDomain.md).

**Mission summary:** Reuse 10.9 resource-value lookup and search-path
resolution to implement the Foundation file relationship APIs.

### `NSString` substring selectors

`-containsString:` uses the 10.9 case-sensitive range search, and
`-localizedCaseInsensitiveContainsString:` uses the 10.9 localized,
case-insensitive range search. Each selector has a separate implementation
record in
[`Foundation/NSString-containsString.md`](Foundation/NSString-containsString.md)
and
[`Foundation/NSString-localizedCaseInsensitiveContainsString.md`](Foundation/NSString-localizedCaseInsensitiveContainsString.md).

**Mission summary:** Provide the two 10.10 substring predicates using existing
Foundation search operations.

### `NSEdgeInsets` and `NSValue`

The `NSEdgeInsets` structure, zero constant, constructor, equality function,
and `NSValue` boxing methods are implemented for the 10.9 SDK build. See
[`Foundation/NSEdgeInsets.md`](Foundation/NSEdgeInsets.md) and
[`Foundation/NSValue-edgeInsets.md`](Foundation/NSValue-edgeInsets.md).

**Mission summary:** Supply the edge-insets data type, C helpers, and `NSValue`
conversions introduced in 10.10.

### Foundation constants

The new tabular Islamic and Umm al-Qura calendar identifier constants and the
three URL-session task priority constants are exported. The calendar strings
do not add calendar-engine support, and the priority values do not change
10.9 URL-session scheduling. See the individual pages for
[`NSCalendarIdentifierIslamicTabular`](Foundation/NSCalendarIdentifierIslamicTabular.md),
[`NSCalendarIdentifierIslamicUmmAlQura`](Foundation/NSCalendarIdentifierIslamicUmmAlQura.md),
and
[`NSURLSessionTaskPriority`](Foundation/NSURLSessionTaskPriority.md).

**Mission summary:** Fill newly introduced Foundation constant symbols while
documenting where their underlying services are not backported.

### `NSDateFormatter -setLocalizedDateFormatFromTemplate:`

Implemented as the 10.10 header's documented equivalent: call
`dateFormatFromTemplate:options:locale:` using the formatter's current locale,
then assign `dateFormat`. See
[`Foundation/NSDateFormatter-setLocalizedDateFormatFromTemplate.md`](Foundation/NSDateFormatter-setLocalizedDateFormatFromTemplate.md).

**Mission summary:** Backport the localized date-template convenience method
without duplicating Foundation's locale-specific format generation.

### `NSOperation -name`

Implemented as a copied, atomic associated-object property. It supplies
diagnostic metadata only and does not change operation scheduling. See
[`Foundation/NSOperation-name.md`](Foundation/NSOperation-name.md).

**Mission summary:** Fill in the operation name selector while preserving
existing `NSOperation` execution behavior.

### `NSStream +getStreamsToHostWithName:port:inputStream:outputStream:`

Implemented as an adapter over the 10.9 `NSHost`-based stream factory. The
10.10 SDK diff retains that factory and marks it deprecated in favor of the
hostname variant. The bound-stream pair selector is implemented with
`CFStreamCreateBoundPair`. See
[`Foundation/NSStream-getStreamsToHostWithName.md`](Foundation/NSStream-getStreamsToHostWithName.md)
and
[`Foundation/NSStream-getBoundStreamsWithBufferSize.md`](Foundation/NSStream-getBoundStreamsWithBufferSize.md).

**Mission summary:** Supply hostname-based stream construction through the
equivalent 10.9 Foundation socket-stream API.

## C and non-Objective-C APIs

`NSEdgeInsetsEqual` is implemented using direct component comparisons. The
initial version-query implementation also relies on the older Gestalt C API,
which is present on the 10.9 system. Additional 10.10-only C functions remain
under review.

**Mission summary:** This section tracks C-level compatibility symbols,
including the implemented edge-insets equality function, separately from
Objective-C selectors.

## Swift

No Swift runtime or standard-library compatibility is provided. Swift was
introduced alongside OS X 10.9, but Swift 1 binaries are not made compatible
with the 10.9 runtime by adding Objective-C selectors. Applications that need
newer Swift runtime symbols or incompatible runtime behavior require separate,
runtime-specific investigation.

**Mission summary:** This section records the current absence of Swift runtime
support and prevents an Objective-C shim from being mistaken for a Swift
compatibility solution.

## Tests

`ATNSProcessInfoCompatibilityTests` verifies version reporting and comparison
and the nominal thermal state. `ATNSFileManagerCompatibilityTests` exercises
file identity and containment using temporary files. `ATNSStringCompatibilityTests`
checks both substring behaviors, and `ATNSGeometryCompatibilityTests` checks
edge-insets construction, equality, and `NSValue` round-tripping.
`ATNSFoundationConstantsTests` checks the exported string and task-priority
values. `ATNSDateFormatterCompatibilityTests` checks localized template
formatting against the documented Foundation equivalent.
`ATNSOperationCompatibilityTests` verifies copied name storage. The tests
require XCTest and must be run on macOS with the project’s Xcode 5 toolchain.
`ATNSStreamCompatibilityTests` checks hostname stream creation and bound-pair
data transfer.

**Mission summary:** These test classes check version compatibility against
the running OS and file relationships against the actual file system.

## General limitations

The library can only fill selectors after it has been loaded into the process.
The executable and library must have a matching architecture. For development
and testing on 10.9, a caller can load the dylib with `DYLD_INSERT_LIBRARIES`;
this does not make the library a universal installer, bypass loader restrictions,
or repair missing symbols required before library initialization. Apps also
remain subject to all other 10.10 API, data-format, and runtime dependencies.

**Mission summary:** This section defines the loader and compatibility boundary
for the current proof of concept.

## References

- [Apple Foundation `ProcessInfo` documentation](https://developer.apple.com/documentation/foundation/processinfo)
- [Apple `operatingSystemVersion` documentation](https://developer.apple.com/documentation/foundation/processinfo/operatingsystemversion), which lists macOS 10.10 as its introduction.
- [Apple `isOperatingSystemAtLeastVersion:` documentation](https://developer.apple.com/documentation/foundation/processinfo/isoperatingsystematleastversion(_:)).
- [Swift.org: ABI Stability and More](https://www.swift.org/blog/abi-stability-and-more/), describing Swift 5 ABI stability and its relevance to Apple operating systems. Swift 1 predates that guarantee.
