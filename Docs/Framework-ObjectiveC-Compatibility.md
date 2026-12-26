# AVFoundation, SceneKit, SpriteKit, and CoreWLAN compatibility

## AVFoundation

`AVMetadataItem` gets 10.10-style identifier/key filtering and conversion.
`AVAssetReaderOutput` gets associated-storage state for final configuration and
reset time ranges. These adapters preserve the 10.9 AVFoundation object model
without attempting to replace media-engine internals.

## SceneKit

The 10.10 action-key helpers use associated-object storage and existing
`SCNNode` child/action operations. `enumerateChildNodesUsingBlock:` walks the
10.9 `childNodes` collection.

## SpriteKit

Centered-path, ellipse-of-size, and rectangle-of-size conveniences use existing
`SKShapeNode` constructors. Node keyed lookup walks 10.9 child names.

## CoreWLAN

`CWWiFiClient` is provided on 10.9 SDK builds using the older `CWInterface`
API for interface discovery. Event monitoring is not fabricated: monitoring
requests report unsupported because 10.9 does not expose the 10.10 client
event-monitoring contract.

**Mission summary:** These framework adapters cover source-compatible selector
and class surfaces that can be expressed with 10.9 media, SceneKit, SpriteKit,
and CoreWLAN primitives.
