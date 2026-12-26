# CoreLocation and Notification Center compatibility

## CoreLocation

The 10.10 `CLLocationManager` monitoring availability and region-state methods
are filled using existing 10.9 location-services APIs and the current
location/region relationship. `CLRegion -containsCoordinate:` uses the region
center and radius for circular regions.

When a current location is unavailable, `requestStateForRegion:` cannot
determine state and does not call the delegate; this avoids reporting inside
or outside without evidence.

## Notification Center

`presentViewControllerInWidget:` adds the view controller's view to the
widget view hierarchy as a 10.9-compatible NSView relationship.

**Mission summary:** These adapters implement region and widget presentation
behavior with 10.9 primitives and do not claim to provide unavailable location
services or monitor state transitions in the background.
