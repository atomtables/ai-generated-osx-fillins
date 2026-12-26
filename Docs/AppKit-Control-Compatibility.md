# AppKit control compatibility

The 10.10 control selectors supply expansion-frame, fit-size, editing,
selection, and draw adapters using 10.9 `NSControl`, `NSText`, and `NSWindow`
behavior. Expansion uses a small padding around the existing frame and fitting
applies the requested size.

The segmented-control convenience reads the selected segment's numeric value.
Popover detachment reports `NO` until 10.9 provides a native detach contract.
Graphics-context construction delegates to the 10.9
`graphicsContextWithGraphicsPort:flipped:` API.

**Mission summary:** This batch adds source-compatible AppKit control methods
with explicit conservative behavior and no fake native rendering.
