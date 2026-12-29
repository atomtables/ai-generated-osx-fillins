# Secondary Framework Compatibility Reference

All frameworks below are shipped as independent dynamic libraries in
`Sources/OSXFillins<Framework>/` and end with a mission summary per class or
framework.

## CoreData (`libOSXFillinsCoreData.dylib`)
- `NSPersistentStoreResult` & `NSPersistentStoreAsynchronousResult`
  (`managedObjectContext`, `operationError`, `cancel`).
- `NSBatchUpdateRequest` / `NSBatchUpdateResult` — emulates batch updates by
  fetching matching objects via `NSFetchRequest`, evaluating KVC/`NSExpression`
  updates, and returning status / updated IDs / count.
- `NSAsynchronousFetchRequest` / `NSAsynchronousFetchResult` — dispatches
  fetch execution via `performBlock:` and invokes `completionBlock`.
- `NSManagedObjectContext`: `name`, `executeRequest:error:`.
- `NSPersistentStoreCoordinator`: `name`, `performBlock:`,
  `performBlockAndWait:` backed by an associated serial GCD queue.

**Mission summary:** Emulates OS X 10.10 CoreData batch-update, async-fetch,
and coordinator concurrency APIs cleanly on top of 10.9 Core Data.

## AVFoundation (`libOSXFillinsAVFoundation.dylib`)
- `AVMetadataItem`: fixed missing `-identifier` selector, added
  `extendedLanguageTag`, `dataType`, bidirectional `identifierForKey:keySpace:` /
  `keySpaceForIdentifier:` / `keyForIdentifier:`, and
  `+metadataItemsFromArray:filteredByIdentifier:`.
- Exported `AVMetadataKeySpaceIcy` and `AVMetadataCommonIdentifier*` constants.
- `AVAssetReaderOutput`: `supportsRandomAccess`, `markConfigurationAsFinal`,
  `resetForReadingTimeRanges:` (associated state; deep multi-pass reset
  requires 10.10 Fig internals).

**Mission summary:** Fixes 10.9 compile failures in `AVMetadataItem` and
supplies canonical identifier filtering over existing AVFoundation metadata APIs.

## CoreLocation (`libOSXFillinsCoreLocation.dylib`)
- Removed unsafe category overrides of existing 10.7/10.8 methods
  (`regionMonitoringAvailable`, `regionMonitoringEnabled`,
  `CLRegion -containsCoordinate:`).
- Added `CLRegionState`, `CLCircularRegion` (forwarding to
  `initCircularRegionWithCenter:radius:identifier:`),
  `CLRegion.notifyOnEntry` / `notifyOnExit`, and
  `CLLocationManager +isMonitoringAvailableForClass:` /
  `-requestStateForRegion:`.

**Mission summary:** Adds the 10.10 CoreLocation region APIs without shadowing
Apple's working Mavericks implementations.

## CoreWLAN (`libOSXFillinsCoreWLAN.dylib`)
- Fixed SDK version guard, added `CWEventType` and `@protocol CWEventDelegate`,
  reused 10.9's `CWKeychainDomain`, and fixed `+[CWWiFiClient interfaceNames]`
  to convert `CWInterface`'s `NSSet *` into `NSArray *`.
- `startMonitoringEventWithType:error:` honestly returns `NO` with
  `CWErrorDomain` / `kCWNotSupportedErr` (no 10.10 `airportd` event stream on 10.9).

**Mission summary:** Exposes accurate `CWWiFiClient` interface discovery backed
by 10.9 `CWInterface` while transparently rejecting unsupported event monitoring.

## SpriteKit (`libOSXFillinsSpriteKit.dylib`)
- Implemented all 10 `SKShapeNode` 10.10 factory methods (`shapeNodeWithPath:`,
  `centered:`, `Rect:`, `RectOfSize:`, `cornerRadius:`, `CircleOfRadius:`,
  `EllipseInRect:`, `EllipseOfSize:`, `Points:count:`) directly over
  `[SKShapeNode node]` and CoreGraphics `CGPath` primitives.
- Fixed `-[SKNode objectForKeyedSubscript:]` to delegate to 10.9's
  `enumerateChildNodesWithName:usingBlock:` (supporting XPath/wildcard syntax).

**Mission summary:** Eliminates all 10.9 SpriteKit `SKShapeNode` and subscript
crashes using native CoreGraphics path construction and SpriteKit search APIs.

## SceneKit (`libOSXFillinsSceneKit.dylib`)
- Added concrete `SCNAction` class and `@protocol SCNActionable` backed by
  `SCNTransaction` animations and completion callbacks.
- Fixed `-[SCNNode enumerateChildNodesUsingBlock:]` to perform true recursive
  pre-order traversal honoring `*stop`.
- Added `SCNVector3Zero`, `SCNVector4Zero`, `SCNMatrix4Identity`, and
  `SCNMatrix4*` math functions over `CATransform3D`.

**Mission summary:** Provides working SceneKit actions, recursive traversal,
and matrix math on Mavericks without depending on 10.10 C3D internals.

## CoreBluetooth (Re-Export Shim)
- OS X 10.10 moved `CoreBluetooth.framework` from
  `/System/Library/Frameworks/IOBluetooth.framework/Versions/A/Frameworks/CoreBluetooth.framework`
  to `/System/Library/Frameworks/CoreBluetooth.framework`.
- `Tools/build-shims.sh` emits a zero-overhead `LC_REEXPORT_DYLIB` proxy
  framework pointing directly at Mavericks' nested `CoreBluetooth.framework`.

**Mission summary:** Solves the OS X 10.10 `CoreBluetooth` relocation
completely at load time via a pure two-level namespace re-export shim.

## LocalAuthentication (`libOSXFillinsLocalAuth.dylib`)
- Exports `LAErrorDomain`, `LAPolicy`, `LAError`, and `LAContext`.
- `canEvaluatePolicy:error:` returns `NO` with `LAErrorTouchIDNotAvailable (-6)`.
- `evaluatePolicy:localizedReason:reply:` validates non-empty `localizedReason`
  (raising `NSInvalidArgumentException` per the 10.10 contract) and calls `reply`
  asynchronously with `LAErrorTouchIDNotAvailable`.

**Mission summary:** Gives 10.10 apps honest Touch ID unavailability semantics
on Mavericks hardware without pretending authentication succeeded.

## NotificationCenter (`libOSXFillinsNotificationCenter.dylib`)
- Provides link-safe `NCUpdateResult`, `NCWidgetProviding`,
  `NCWidgetController`, `NCWidgetListViewController`, and
  `NCWidgetSearchViewController`.
- Today Widget extension hosting requires 10.10's PlugInKit host daemon and is
  unavailable on OS X 10.9.

**Mission summary:** Prevents missing-framework load failures while clearly
documenting that live Today Widgets require OS X 10.10's Notification Center host.

## CoreImage (`libOSXFillinsAppKit.dylib`)
- Implements `CIQRCodeFeature`, `CIRectangleFeature`, and exports 13 new 10.10
  detector and noise-reduction key constants.
- Smart filters (`CISmart*`) and live QR/rectangle detectors are not present in
  10.9 CoreImage.

**Mission summary:** Supplies 10.10 CoreImage feature classes and constants
without attempting to reimplement proprietary image-analysis filters.
