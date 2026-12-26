# Compatibility implementation progress

This file tracks the staged work of bringing 10.10-era applications to OS X
10.9 with functional compatibility implementations. A declaration found in
the SDK diff is a candidate, not proof that a runtime implementation is
missing or that a safe substitute exists. Every completed API should have its
own `Docs/<framework>/<API>.md` entry describing the source, implementation,
behavior, tests, and remaining gaps.

## Stage 0: Establish the project

- [x] Create an Xcode 5-era OS X 10.9 dynamic-library project.
- [x] Add an XCTest target and a first Foundation category.
- [x] Document loader constraints and the current Swift-runtime limitation.

## Stage 1: Audit the 10.9-to-10.10 SDK diff

- [x] Read the supplied unified diff at
  `.copilot/uploads/2026-12-26-463a0d5e/differences_between_osx10.9_and_osx10.10_system_library_frameworks.txt`.
- [x] Identify the `NSProcessInfo` version declarations in
  `Foundation.framework/Headers/NSProcessInfo.h`.
- [x] Identify `NSProcessInfo` thermal-state declarations and
  `NSFileManager` relationship APIs from their 10.10 SDK headers.
- [x] Record framework-level change counts in `Docs/SDKDiff.md`.
- [ ] Deduplicate SDK version aliases and extract a reviewed per-API candidate
  inventory before treating raw diff lines as implementation work.

## Stage 2: Implement Foundation compatibility APIs

- [x] Implement `-isOperatingSystemAtLeastVersion:`.
- [x] Implement `-operatingSystemVersion`.
- [x] Implement thermal-state enums, property, and notification name with
  the documented nominal behavior on unsupported 10.9 systems.
- [x] Implement `NSURLRelationship` and both `NSFileManager` relationship
  selectors.
- [x] Implement `NSString` substring predicates and the `NSEdgeInsets` /
  `NSValue` geometry surface.
- [x] Export the 10.10 Islamic calendar identifier and URL session task
  priority constants, without claiming to backport their associated engines.
- [x] Implement `NSDateFormatter -setLocalizedDateFormatFromTemplate:` using
  the exact equivalent operation given by its 10.10 SDK documentation.
- [x] Implement `NSOperation.name` as copied diagnostic metadata.
- [x] Implement the hostname-based `NSStream` factory using the 10.9 host-based
  factory retained in the SDK diff.
- [x] Implement the bound-stream factory using 10.9
  `CFStreamCreateBoundPair` and test bidirectional stream data transfer.
- [x] Add AVFoundation metadata/filter and asset-reader state adapters.
- [x] Add SceneKit action-key and child enumeration adapters.
- [x] Add SpriteKit shape-size and keyed-child adapters.
- [x] Add a 10.9 CoreWLAN `CWWiFiClient` interface discovery adapter; event
  monitoring remains explicitly unsupported.
- [x] Add CoreLocation region contains/request-state compatibility and
  Notification Center view-controller presentation using 10.9 primitives.
- [x] Add AppKit control sizing/editing/segmented/popover/graphics-context
  compatibility adapters.
- [x] Add focused XCTest coverage and a dedicated page for each selector,
  enum, or notification symbol.
- [ ] Build and execute the XCTest suite with Xcode 5 and the OS X 10.9 SDK.
  This session runs on Linux and has no `xcodebuild` or Apple SDK.

## Stage 3: Framework compatibility implementation

- [x] Review and implement version, thermal-state, file-relationship,
  substring, edge-insets, date-formatting, and low-risk constant APIs grounded
  in 10.9 primitives.
- [ ] Continue extracting a deduplicated, reviewed per-API candidate inventory
  from the SDK diff.
- [ ] Repeat the review for AppKit and other frameworks, recording APIs that
  cannot be implemented safely as unsupported rather than adding stubs.

## Stage 4: Broader runtime and release validation

- [ ] Research Swift 1 runtime compatibility separately from Objective-C
  selector filling; do not claim Swift support until actual binaries are
  validated on 10.9.
- [ ] Validate library loading, architecture compatibility, and test execution
  on OS X 10.9 and 10.10.
- [ ] Publish a reviewed implementation matrix covering implemented, deferred,
  unsupported, and unverified APIs.

## Current checkpoint

The Foundation and initial AppKit batches are implemented in source and have
focused XCTest coverage, but the tests have not run because Xcode is
unavailable in the Linux environment. The deduplicated inventory identifies
2,828 method declarations, 433 constants, and 322 enums across public headers.
This is a raw declaration inventory, not a completed implementation count.
Framework-by-framework implementation and status documentation remain in
progress.
