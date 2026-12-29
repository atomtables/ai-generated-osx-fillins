//
// AppDelegate.swift — Entry point for YosemiteSwiftApp (OS X 10.10 Swift Cocoa app).
// Supports interactive mode and --self-test verification mode.
//

import Cocoa

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    let splitVC = MainSplitViewController()

    func applicationDidFinishLaunching(notification: NSNotification) {
        let style: Int = NSTitledWindowMask | NSClosableWindowMask |
                         NSResizableWindowMask | NSFullSizeContentViewWindowMask
        window = NSWindow(
            contentRect: NSMakeRect(220, 220, 640, 400),
            styleMask: style,
            backing: .Buffered,
            defer: false
        )
        window.title = "Yosemite Swift App"
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .Hidden

        let accessory = NSTitlebarAccessoryViewController()
        accessory.view = NSView(frame: NSMakeRect(0, 0, 100, 22))
        accessory.layoutAttribute = .Right
        window.addTitlebarAccessoryViewController(accessory)

        window.contentViewController = splitVC

        let selfTest = Process.arguments.contains("--self-test")
        if selfTest {
            window.layoutIfNeeded()
            if splitVC.splitViewItems.count != 2 || !splitVC.vibrancyView.allowsVibrancy {
                fputs("FAIL: YosemiteSwiftApp self-test invariants failed\n", stderr)
                exit(1)
            }
            print("YosemiteSwiftApp --self-test: ALL CHECKS PASSED")
            exit(0)
        }

        window.makeKeyAndOrderFront(nil)
    }
}
