# Objective-C implementation inventory

This inventory is derived from the supplied 10.9-to-10.10 SDK framework diff.
It separates declaration counts from implemented APIs and records the
implementation boundary.

## Deduplicated declaration counts

The canonical public-header inventory contains:

- 2,828 method declarations
- 433 exported constants
- 322 enum declarations

These are raw unique declaration lines/headers, not a complete claim of
runtime symbols: deprecation declarations, property reformulations, repeated
availability annotations, and framework aliases are included. The inventory
must be processed by framework and symbol before implementation status can be
marked complete.

## Framework method declaration concentration

| Framework | Method declarations |
| --- | ---: |
| Foundation | 594 |
| AppKit | 565 |
| WebKit | 472 |
| AVFoundation | 193 |
| GameKit | 170 |
| SpriteKit | 146 |
| SceneKit | 138 |
| CloudKit | 95 |
| CoreBluetooth | 68 |
| CoreWLAN | 65 |
| CoreData | 42 |
| MultipeerConnectivity | 38 |
| OpenDirectory | 37 |
| IOBluetooth | 37 |
| CoreLocation | 20 |
| MapKit | 19 |
| NotificationCenter | 19 |
| QuartzCore | 18 |

## Implemented Objective-C areas

- `NSProcessInfo` OS version and thermal-state APIs
- `NSFileManager` relationship APIs
- `NSString` containment and encoding detection
- `NSEdgeInsets` and `NSValue`
- `NSDateFormatter` localized template formatting
- `NSURLRelationship`
- `NSOperation` name and quality metadata
- `NSStream` hostname and bound-pair factories
- `NSLengthFormatter`, `NSMassFormatter`, `NSEnergyFormatter`
- NSURL session cache, credential, and protocol task adaptations
- NSURL alias resolution and promised-item best-effort behavior
- `NSFileVersion` nonlocal completion adaptation
- AppKit constraints, label colors, gesture storage, view controllers,
  window content/titlebar helpers, outline children, and workspace launching

## Deferred or service-backed areas

APIs that depend on operating-system services unavailable or newly exposed in
10.10 remain deferred until their 10.9 primitive can be verified. Examples
include handoff/activity, iCloud and metadata service behavior, extension/item
providers, CloudKit, GameKit, SpriteKit/SceneKit runtime differences, and
hardware/Bluetooth/WLAN APIs.

**Mission summary:** This is the current objective-C implementation matrix;
raw inventory counts are not treated as completed work, and each implemented
area must retain focused tests and a dedicated API document.
