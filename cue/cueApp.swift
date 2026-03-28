import SwiftUI

@main
struct cueApp: App {

    // wire in AppDelegate to set up the menu bar
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // no windows — cue lives entirely in the menu bar
        Settings { EmptyView() }
    }
}
