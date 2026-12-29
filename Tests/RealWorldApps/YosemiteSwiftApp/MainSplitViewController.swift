//
// MainSplitViewController.swift — Real-world OS X 10.10 Swift Cocoa UI.
//

import Cocoa

class MainSplitViewController: NSSplitViewController {
    let vibrancyView = NSVisualEffectView(frame: NSMakeRect(0, 0, 200, 320))
    let titleLabel = NSTextField(frame: NSZeroRect)
    var clickCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()

        vibrancyView.material = .Dark
        vibrancyView.blendingMode = .BehindWindow
        vibrancyView.state = .FollowsWindowActiveState

        let sidebarVC = NSViewController()
        sidebarVC.view = vibrancyView
        let click = NSClickGestureRecognizer(target: self, action: "handleSidebarClick:")
        vibrancyView.addGestureRecognizer(click)

        let editorVC = NSViewController()
        editorVC.view = NSView(frame: NSMakeRect(0, 0, 440, 320))

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.editable = false
        titleLabel.bordered = false
        titleLabel.drawsBackground = false
        titleLabel.stringValue = "Swift on OS X 10.10"
        titleLabel.textColor = NSColor.labelColor()
        titleLabel.font = NSFont.boldSystemFontOfSize(20.0)
        editorVC.view.addSubview(titleLabel)

        NSLayoutConstraint.activateConstraints([
            NSLayoutConstraint(
                item: titleLabel, attribute: .Leading, relatedBy: .Equal,
                toItem: editorVC.view, attribute: .Leading, multiplier: 1.0, constant: 20.0
            ),
            NSLayoutConstraint(
                item: titleLabel, attribute: .Top, relatedBy: .Equal,
                toItem: editorVC.view, attribute: .Top, multiplier: 1.0, constant: 44.0
            )
        ])

        addSplitViewItem(NSSplitViewItem(viewController: sidebarVC))
        addSplitViewItem(NSSplitViewItem(viewController: editorVC))
    }

    func handleSidebarClick(sender: NSClickGestureRecognizer) {
        clickCount += 1
    }
}
