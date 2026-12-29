# Foundation 10.10 Compatibility Class & Category Reference

Every class and category below is implemented in `Sources/OSXFillinsFoundation/`
(`libOSXFillinsFoundation.dylib`) and ends with a mission summary.

## `NSProcessInfo`
- `operatingSystemVersion` & `isOperatingSystemAtLeastVersion:` — reads
  `/System/Library/CoreServices/SystemVersion.plist` (zero deprecated `Gestalt`
  warnings), with `sysctlbyname("kern.osrelease")` sandbox fallback and optional
  `OSXFILLINS_SPOOF_OS` override.
- `thermalState` (10.10.3) returns `NSProcessInfoThermalStateNominal` as
  permitted by Apple's header; `NSProcessInfoThermalStateDidChangeNotification`
  is exported but not posted.

**Mission summary:** Delivers warning-free OS version queries, sandbox
resilience, and documented thermal-state defaults on Mavericks.

## `NSURLQueryItem` & `NSURLComponents`
- `NSURLQueryItem` (`<NSSecureCoding, NSCopying>`): `queryItemWithName:value:`,
  `initWithName:value:`, `name`, `value`, `isEqual:`, `hash`, `description`.
- `NSURLComponents`: `string`, `queryItems` getter/setter with RFC 3986
  percent-encoding/decoding (reserving `&=+;#`).

**Mission summary:** Provides complete, dependency-free URL query item parsing
and encoding identical to the OS X 10.10 contract.

## `NSDateComponentsFormatter` & `NSDateIntervalFormatter`
- `NSDateComponentsFormatter`: `unitsStyle` (positional, abbreviated, short,
  full, spell-out), `allowedUnits`, `zeroFormattingBehavior`, `calendar`,
  `maximumUnitCount`, approximation/time-remaining phrases,
  `stringFromDateComponents:`, `stringFromDate:toDate:`, `stringFromTimeInterval:`,
  `+localizedStringFromDateComponents:unitsStyle:`.
- `NSDateIntervalFormatter`: `locale`, `calendar`, `timeZone`, `dateTemplate`,
  `dateStyle`, `timeStyle`, `stringFromDate:toDate:` using 10.9
  `NSDateFormatter +dateFormatFromTemplate:options:locale:`.

**Mission summary:** Backports both new 10.10 date-quantity and date-range
formatters on top of 10.9 Foundation calendar and formatter primitives.

## `NSLengthFormatter`, `NSMassFormatter` & `NSEnergyFormatter`
- Fixed **all** enum values to match `MacOSX10.10.sdk` bitshifted integers
  (`Inch = (5<<8)+1`, `Ounce = (6<<8)+1`, `Calorie = (7<<8)+1`,
  `Kilocalorie = (7<<8)+2`, etc.).
- Fixed `NSFormattingContext` (0–5) and `NSFormattingUnitStyle` (1–3; default
  `Medium`), atomic `numberFormatter`, `forPersonHeightUse`/`forPersonMassUse`/
  `forFoodEnergyUse`, `unitStringFrom*`, `stringFrom*`, `stringForObjectValue:`,
  locale-aware metric/imperial conversion, and `getObjectValue:` returning `NO`.

**Mission summary:** Replaces an earlier buggy prototype with exact 10.10
ABI-compatible unit formatters.

## `NSFileAccessIntent` & `NSFileCoordinator`
- `NSFileAccessIntent`: `readingIntentWithURL:options:`,
  `writingIntentWithURL:options:`, `URL`.
- `NSFileCoordinator`: `purposeIdentifier`,
  `coordinateAccessWithIntents:queue:byAccessor:` dispatching 10.9 synchronous
  coordination asynchronously onto a background queue and invoking the accessor
  on the caller's queue.

**Mission summary:** Adapts 10.10 intent-based file coordination cleanly to
10.9's synchronous `NSFileCoordinator` primitives.

## `NSBackgroundActivityScheduler`
- Uses `dispatch_source_t` timers on the QoS-mapped global queue wrapped with
  10.9 `NSProcessInfo -beginActivityWithOptions:NSActivityBackground reason:`.
- `shouldDefer` returns `NO` (no Duet energy daemon on 10.9).

**Mission summary:** Provides functional repeating and one-shot background
scheduling backed by GCD timers and Mavericks App Nap activity tokens.

## `NSOperation`, `NSOperationQueue`, `NSThread` & `NSTask`
- `NSOperation.name` (copied associated object).
- `NSOperation.qualityOfService` (maps to `queuePriority`).
- `NSOperationQueue.qualityOfService` and `underlyingQueue` (moved off `NSOperation`!).
- `NSThread.qualityOfService` (maps to `threadPriority`).
- `NSTask.qualityOfService` (associated metadata).

**Mission summary:** Supplies accurate 10.10 class placement and best-effort
priority mapping for Quality of Service across Foundation concurrency classes.

## `NSURL`, `NSFileVersion`, `NSFileManager`, `NSString`, `NSStream`, `NSDateFormatter`
- `NSURL +URLByResolvingAliasFileAtURL:options:error:` now checks
  `NSURLIsAliasFileKey`, rejects `NSURLBookmarkResolutionWithSecurityScope`, and
  reads alias data via `+[NSURL bookmarkDataWithContentsOfURL:error:]`.
- `NSURL` promised-item methods delegate to `checkResourceIsReachableAndReturnError:`
  and `resourceValuesForKeys:error:` without swallowing errors.
- `NSFileVersion +getNonlocalVersionsOfItemAtURL:completionHandler:` returns `@[]`
  honestly (no iCloud Drive `bird` daemon on 10.9).
- `NSFileManager -getRelationship:` handles `domainMask == 0`.
- `NSString` guards `nil`/empty arguments in `containsString:` and honors all
  encoding-detection keys with `AllowLossyKey` defaulting to `YES` and returning
  `0` on failure.
- `NSStream +getStreamsToHostWithName:port:inputStream:outputStream:` uses
  non-blocking `CFStreamCreatePairWithSocketToHost`.
- `NSDateFormatter`/`NSNumberFormatter`/`NSByteCountFormatter` expose
  `formattingContext`.

**Mission summary:** Hardens existing Foundation shims to eliminate crashes,
blocking DNS calls, and contract mismatches on OS X 10.9.

## `NSURLSessionConfiguration`, `NSURLSessionTask`, `NSURLCache`, `NSURLCredentialStorage`, `NSURLProtocol` & `NSHTTPCookieStorage`
- Fixed `NSURLProtocol.task` from unsafe `OBJC_ASSOCIATION_ASSIGN` to
  `OBJC_ASSOCIATION_COPY_NONATOMIC`, with `originalRequest` fallback.
- Credential storage and cache task completion handlers dispatch asynchronously.
- Added `NSURLSessionConfiguration +backgroundSessionConfigurationWithIdentifier:`,
  `discretionary`, `sharedContainerIdentifier`, `NSURLSessionTask.priority`, and
  `NSHTTPCookieStorage` task/date helpers.

**Mission summary:** Fixes memory-safety issues and rounds out the 10.10
`NSURLSession` task-overload surface on top of 10.9's URL loading system.

## `NSUserNotificationAction`, `NSUserActivity`, `NSExtensionItem` & `NSItemProvider`
- `NSUserNotificationAction` + `NSUserNotification.additionalActions` /
  `additionalActivationAction` (associated storage; 10.9 Notification Center UI
  ignores extra actions).
- `NSUserActivity` (local state container; `getContinuationStreamsWithCompletionHandler:`
  honestly returns `NSUserActivityConnectionUnavailableError` because Handoff
  requires 10.10's `useractivityd`).
- `NSExtensionItem` (`<NSCopying, NSSecureCoding>`) and `NSItemProvider`
  (in-memory UTI-conforming item storage/loading; out-of-process extension
  hosting requires 10.10 PlugInKit).

**Mission summary:** Provides complete in-process data containers and honest
error reporting for 10.10 Continuity, notification action, and extension APIs.
