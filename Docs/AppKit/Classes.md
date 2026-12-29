# AppKit 10.10 Compatibility Class & Category Reference

Every class and category below is implemented in `Sources/OSXFillinsAppKit/`
(`libOSXFillinsAppKit.dylib`) and ends with a mission summary.

## `NSVisualEffectView` & `NSView (ATOSXFillinsVibrancy)`
- Implements `material`, `blendingMode`, `state`, `maskImage`,
  `interiorBackgroundStyle`, `NSCoding` persistence, and `allowsVibrancy`.
- Because OS X 10.9 WindowServer lacks 10.10's `CGSWindowBackdrop*` live blur
  compositing, `drawRect:` renders a translucent material tint matched to
  active/inactive window state.

**Mission summary:** Lets 10.10 Yosemite apps instantiate and display
`NSVisualEffectView` hierarchies cleanly on Mavericks with an honest
translucent fallback.

## `NSGestureRecognizer` Family & `NSView (ATOSXFillinsGestures)`
- Implements `NSGestureRecognizer`, `NSClickGestureRecognizer`,
  `NSPanGestureRecognizer`, `NSPressGestureRecognizer`,
  `NSMagnificationGestureRecognizer`, `NSRotationGestureRecognizer`,
  `NSGestureRecognizerDelegate`, and `NSView.gestureRecognizers` /
  `addGestureRecognizer:` / `removeGestureRecognizer:`.
- Installs a `+load` swizzle on `NSWindow -sendEvent:` (guarded by
  `ATIsRunningPreYosemite()`) that hit-tests and forwards mouse, magnify, and
  rotate events to enabled gesture recognizers before calling the original
  `sendEvent:`.

**Mission summary:** Brings 10.10 gesture recognizer classes and real event
dispatch to Mavericks views without requiring 10.10 AppKit internals.

## `NSViewController`, `NSWindow` & `NSWindowController`
- Full 10.10 `NSViewController` lifecycle (`viewDidLoad`, `isViewLoaded`,
  `viewWillAppear`/`DidAppear`/`WillDisappear`/`DidDisappear`,
  `preferredContentSize`, `updateViewConstraints`, `viewWillLayout`/`DidLayout`).
- Correct container APIs (`parentViewController`, `childViewControllers`,
  `addChildViewController:` **without** forcing subview attachment,
  `insertChildViewController:atIndex:`, `removeChildViewControllerAtIndex:`,
  `removeFromParentViewController`).
- Correct presentation APIs (`presentViewController:animator:`,
  `presentViewControllerAsSheet:`, `presentViewControllerAsModalWindow:`,
  `presentViewController:asPopoverRelativeToRect:ofView:preferredEdge:behavior:`,
  `transitionFromViewController:toViewController:options:completionHandler:`,
  `dismissViewController:`, `dismissController:`, `presentedViewControllers`,
  `presentingViewController`).
- `NSWindow`: `+windowWithContentViewController:` (full window style mask,
  preferred size, title binding), `contentViewController`, `titleVisibility`,
  `titlebarAppearsTransparent`, `contentLayoutRect`,
  `trackEventsMatchingMask:timeout:mode:handler:`.
- `NSWindowController`: `contentViewController`, `storyboard`, `dismissController:`.

**Mission summary:** Delivers the complete OS X 10.10 view-controller
container, lifecycle, and presentation contract on top of 10.9 sheets,
windows, popovers, and `NSAnimationContext`.

## `NSSplitViewController`, `NSSplitViewItem`, `NSTabViewController`, `NSTabViewItem` & `NSTitlebarAccessoryViewController`
- `NSSplitViewController` / `NSSplitViewItem`: wraps `NSSplitView` and
  `NSViewController` containment with `add`/`insert`/`remove`, `canCollapse`,
  `collapsed`, and `toggleSidebar:`.
- `NSTabViewController` / `NSTabViewItem`: wraps `NSTabView` with
  `+tabViewItemWithViewController:`, `image`, and `viewController`.
- `NSTitlebarAccessoryViewController` & `NSWindow (ATOSXFillinsTitlebar)`:
  manages accessory view controllers and attaches their views along the top
  edge of `window.contentView` (since 10.9 `NSThemeFrame` does not expose
  native Yosemite titlebar accessory slots).

**Mission summary:** Provides working container view-controller classes and
best-effort titlebar accessory placement on OS X 10.9.

## `NSStoryboard`, `NSStoryboardSegue` & `NSSeguePerforming`
- Reads compiled `.storyboardc/Info.plist` (`NSStoryboardDesignatedEntryPointIdentifier`,
  `NSStoryboardIdentifierToNibNameMap`) and instantiates scene nibs via
  10.9 `NSNib`, associating the owning storyboard with resulting controllers.
- `NSStoryboardSegue` supports `segueWithIdentifier:source:destination:performHandler:`
  and `perform`.

**Mission summary:** Enables 10.10 compiled storyboard bundles to load scenes
and execute segues directly on Mavericks.

## `NSLayoutConstraint`, `NSColor`, `NSAppearance`, `NSClipView` & `NSScrollView`
- `NSLayoutConstraint.active` / `+activateConstraints:` /
  `+deactivateConstraints:` computes the **lowest common ancestor** view and
  raises `NSInvalidArgumentException` if none exists.
- `NSColor`: `labelColor`, `secondaryLabelColor`, `tertiaryLabelColor`,
  `quaternaryLabelColor`.
- `NSAppearance.allowsVibrancy` safely queries `name` via KVC without assuming
  10.10 SDK declarations; exports `NSAppearanceNameVibrantDark`/`VibrantLight`
  and `NSFontWeight*` (9) / `NSFontWidth*` (3) constants.
- Removed the previous broken `NSClipView.constrainScrollPoint:` override
  (present since 10.0); added `contentInsets`, `scrollerInsets`, and
  `automaticallyAdjustsContentInsets`.

**Mission summary:** Fixes Auto Layout activation semantics, preserves real
10.9 scroll-point behavior, and exports core Yosemite color/font constants.

## `NSControl`, `NSTextField`, `NSSegmentedControl`, `NSGraphicsContext` & `NSImage`
- `NSControl`: non-mutating `sizeThatFits:` via `NSCell -cellSizeForBounds:`,
  and cell forwarding for `highlighted`, `controlSize`, `lineBreakMode`,
  `usesSingleLineMode`, `expansionFrameWithFrame:`,
  `drawWithExpansionFrame:inView:`, `editWithFrame:...`, `selectWithFrame:...`,
  and `endEditing:` (never mutating `self.frame`).
- `NSTextField`: forwards `placeholderString` and `placeholderAttributedString`
  to `NSTextFieldCell`.
- `NSSegmentedControl.doubleValueForSelectedSegment` (10.10.3 convenience).
- `NSGraphicsContext`: `+graphicsContextWithCGContext:flipped:` and `CGContext`.
- `NSImage`: `capInsets` and `resizingMode`.
- Note: `popoverShouldDetach:` belongs on `NSPopoverDelegate`, not `NSPopover`,
  and was removed from `NSPopover`.

**Mission summary:** Eliminates frame-mutating control bugs and forwards
AppKit 10.10 convenience selectors directly to existing 10.9 cell primitives.

## `NSStatusBarButton`, `NSStatusItem`, `NSPathControlItem`, `NSPathControl`, `NSAccessibilityElement`, `NSWorkspace` & `NSOutlineView`
- `NSStatusBarButton` & `NSStatusItem.button`: lazily creates and attaches a
  real `NSButton` subclass as the status item's view.
- `NSPathControlItem` & `NSPathControl`: wraps `NSPathComponentCell` with
  `pathItems`, `clickedPathItem`, `editable`, `allowedTypes`, and placeholders.
- `NSAccessibilityElement`, `NSAccessibilityFrameInView`, and
  `NSAccessibilityPointInView`: bridges new accessibility element APIs to 10.9's
  informal `accessibilityAttributeNames` / `accessibilityAttributeValue:` protocol.
- `NSWorkspace`: fixed `openURL:options:configuration:error:` and
  `openURLs:withApplicationAtURL:options:configuration:error:` to resolve the
  real target app via `URLForApplicationToOpenURL:` / `launchApplicationAtURL:`;
  returns `NO` for 10.10-only accessibility display preferences.
- `NSOutlineView`: delegates `numberOfChildrenOfItem:` and `child:ofItem:` to
  `dataSource`.

**Mission summary:** Covers the remaining P0/P1 AppKit classes and fixes
`NSWorkspace` launch reporting so 10.10 desktop apps interact accurately with
Mavericks system services.

## Honest Limitations (WindowServer, Handoff & Force Touch)
- Live behind-window blur (`CGSWindowBackdrop*`, `CABackdropLayer`, `CAProxyLayer`).
- Chromeless unified Yosemite titlebars (`NSFullSizeContentViewWindowMask` native frame layout).
- Dark menu bar and system Increase Contrast / Reduce Transparency preferences.
- Force Touch / Taptic Engine (10.10.3: `NSPressureConfiguration`, `springLoaded`, `maxAcceleratorLevel`).
- Out-of-process App Extensions / Share panels and Handoff (`useractivityd`).

**Mission summary:** Clearly records every AppKit surface bound to 10.10
WindowServer, hardware, or daemon internals rather than fabricating native parity.
