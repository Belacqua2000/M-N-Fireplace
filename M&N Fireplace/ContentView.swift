import SwiftUI
import Playgrounds
import AVKit

struct ContentView: View {
    @AppStorage("Volume") private var volume: Double = 1
    @State private var player: AVQueuePlayer?
    @State private var playerLooper: AVPlayerLooper?
    @State private var audioPlayer: AVAudioPlayer?
    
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
        .onAppear(perform: startPlayback)
        .onDisappear {
            player?.pause()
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
        
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        
        audioPlayer?.numberOfLoops = -1
        
        #if !os(macOS)
        if #available(anyAppleOS 27.0, *) {
            try await session.activate()
        } else {
            try session.setActive(true)
        }
        #endif
    }
    
    private func startPlayback() {
        guard let player, let audioPlayer else { return }
        
        player.isMuted = true
        player.play()
        
        audioPlayer.play()
    }
}

#Preview {
    ContentView()
}
