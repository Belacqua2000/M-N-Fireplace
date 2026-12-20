import SwiftUI
import AVFoundation

@main struct MandNFireplace: App {
    init() {
        Self.enablePlaybackObservation()
    }

    static func enablePlaybackObservation() {
        if #available(iOS 26, macOS 26, tvOS 26, visionOS 26, *), !AVPlayer.isObservationEnabled {
            AVPlayer.isObservationEnabled = true
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
