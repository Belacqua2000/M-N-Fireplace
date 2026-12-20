import SwiftUI
import Playgrounds
import AVKit

struct ContentView: View {
    @AppStorage("Volume") private var volume: Double = 1
    @State private var player: AVQueuePlayer?
    @State private var playerLooper: AVPlayerLooper?
    @State private var audioPlayer: AVAudioPlayer?
    @State private var playbackObservation: NSKeyValueObservation?
    
    var body: some View {
        VStack {
            if let player, let audioPlayer {
                #if os(macOS)
                VideoPlayer(player: player)
                #else
                VideoPlayerController(videoPlayer: player, audioPlayer: audioPlayer, volume: $volume)
                #endif
            }
        }
        .ignoresSafeArea()
        .task {
            setupPlayer()
            try? await setupAudioSession()
            startPlayback()
        }
        .onChange(of: player?.timeControlStatus, initial: true) {
            if #available(iOS 26, macOS 26, tvOS 26, visionOS 26, *) {
                updateAudioPlayback()
            }
        }
        .onAppear(perform: startPlayback)
        .onDisappear {
            player?.pause()
            audioPlayer?.pause()
        }
    }
    
    private func setupPlayer() {
        guard let url = Bundle.main.url(
            forResource: "Fireplace",
            withExtension: "mp4"
        ) else {
            return
        }
        
        let item = AVPlayerItem(url: url)
        
        let player = AVQueuePlayer(playerItem: item)
        playerLooper = AVPlayerLooper(
            player: player,
            templateItem: item
        )
        
        self.player = player
    }
    
    private func setupAudioSession() async throws {
        #if !os(macOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: .mixWithOthers)
        #endif
        
        guard let url = Bundle.main.url(
            forResource: "Fireplace",
            withExtension: "m4a"
        ) else {
            return
        }
        
        let audioPlayer = try AVAudioPlayer(contentsOf: url)
        audioPlayer.numberOfLoops = -1
        self.audioPlayer = audioPlayer

        if #unavailable(iOS 26, macOS 26, tvOS 26, visionOS 26), let player {
            observePlayback(of: player, audioPlayer: audioPlayer)
        }
        
        #if !os(macOS)
        if #available(anyAppleOS 27.0, *) {
            try await session.activate()
        } else {
            try session.setActive(true)
        }
        #endif
    }
    
    private func observePlayback(of player: AVPlayer, audioPlayer: AVAudioPlayer) {
        playbackObservation = player.observe(\.timeControlStatus, options: [.initial, .new]) { _, change in
            let shouldPlayAudio = change.newValue == .playing
            DispatchQueue.main.async {
                if shouldPlayAudio {
                    audioPlayer.play()
                } else {
                    audioPlayer.pause()
                }
            }
        }
    }

    private func updateAudioPlayback() {
        guard let audioPlayer else { return }

        if player?.timeControlStatus == .playing {
            audioPlayer.play()
        } else {
            audioPlayer.pause()
        }
    }

    private func startPlayback() {
        guard let player, audioPlayer != nil else { return }

        player.isMuted = true
        player.play()
        updateAudioPlayback()
    }
}

#Preview {
    let _ = MandNFireplace.enablePlaybackObservation()
    ContentView()
}
