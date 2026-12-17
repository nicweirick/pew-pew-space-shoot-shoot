#if os(watchOS)
import SwiftUI

@main
struct PewPewWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchGameView()
        }
    }
}
#endif
