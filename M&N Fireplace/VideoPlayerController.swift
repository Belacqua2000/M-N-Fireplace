//
//  VideoPlayerController.swift
//  M&N Fireplace
//
//  Created by Nick Baughan on 09/12/2026.
//

import SwiftUI
import AVKit

#if canImport(UIKit)
struct VideoPlayerController: UIViewControllerRepresentable {
    let videoPlayer: AVPlayer
    let audioPlayer: AVAudioPlayer
    @Binding var volume: Double
    
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = videoPlayer
        controller.speeds = []
        controller.requiresLinearPlayback = true
        #if os(tvOS)
//        controller.playbackControlsIncludeTransportBar = false
        controller.playbackControlsIncludeInfoViews = false
        
        let volumeImage = UIImage(systemName: "speaker.wave.2")
        audioPlayer.volume = Float(volume)
        
        let volumeActions = [0, 0.25, 0.5, 0.75, 1].map { value in
            UIAction(title: value.formatted(.percent), state: audioPlayer.volume == value ? .on : .off) { action in
                // Update the current playback speed.
                volume = Double(value)
                action.state = .on
            }
        }
        
        let volumeMenu = UIMenu(title: "Volume",
                             image: volumeImage,
                             options: [.singleSelection],
                             children: volumeActions)
        
        controller.transportBarCustomMenuItems = [volumeMenu]
        #endif
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        audioPlayer.volume = Float(volume)
    }
}
#endif
