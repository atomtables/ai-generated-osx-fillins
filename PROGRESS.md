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
- [x] Record framework-level change counts in `Docs/SDKDiff.md`.
- [ ] Deduplicate SDK version aliases and extract a reviewed per-API candidate
  inventory before treating raw diff lines as implementation work.

## Stage 2: Implement `NSProcessInfo` version support

- [x] Implement `-isOperatingSystemAtLeastVersion:`.
- [x] Implement `-operatingSystemVersion`.
- [x] Add tests for current-version reporting and major/minor/patch comparisons.
- [x] Add a dedicated document for each implemented selector.
- [ ] Build and execute the XCTest suite with Xcode 5 and the OS X 10.9 SDK.
  This session runs on Linux and has no `xcodebuild` or Apple SDK.

## Stage 3: Prioritize the next compatibility APIs

- [ ] Review Foundation additions from the SDK diff and select one with a
  behavior that can be faithfully implemented using APIs available on 10.9.
- [ ] Implement the selected API, add focused tests, and add its individual
  documentation page.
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

Stage 2 is implemented in source and has focused XCTest coverage, but the
tests have not run because Xcode is unavailable in the Linux environment.
Stage 1 has initial framework-level counts and a first reviewed Foundation
candidate; API-level deduplication and prioritization remain in progress. This
project is a starting point, not a complete 10.10 compatibility layer.
