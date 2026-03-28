import SwiftUI
import AppKit

class SpotifyManager: ObservableObject {
    @Published var trackName: String   = "Not Playing"
    @Published var artistName: String  = ""
    @Published var albumArtURL: String = ""
    @Published var isPlaying: Bool     = false
    @Published var spotifyOpen: Bool   = false

    private var timer: Timer?
    private let bgQueue = DispatchQueue(label: "cue.spotify", qos: .utility)

    init() { startPolling() }

    func startPolling() {
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }

    func refresh() {
        bgQueue.async { [weak self] in self?.fetchState() }
    }

    private func fetchState() {
        let script = """
        if application "Spotify" is running then
            tell application "Spotify"
                set t to name of current track
                set a to artist of current track
                set u to artwork url of current track
                set p to (player state is playing)
                return "open|" & t & "|" & a & "|" & u & "|" & p
            end tell
        else
            return "closed"
        end if
        """
        guard let raw = runScript(script) else { return }
        let parts = raw.components(separatedBy: "|")
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if parts[0] == "closed" {
                self.spotifyOpen = false; self.trackName = "Open Spotify to play"
                self.artistName = ""; self.isPlaying = false
            } else if parts.count >= 5 {
                self.spotifyOpen = true; self.trackName = parts[1]
                self.artistName = parts[2]; self.albumArtURL = parts[3]
                self.isPlaying = parts[4] == "true"
            }
        }
    }

    func playPause() {
        bgQueue.async { [weak self] in
            self?.runScript(#"tell application "Spotify" to playpause"#)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self?.refresh() }
        }
    }

    func nextTrack() {
        bgQueue.async { [weak self] in
            self?.runScript(#"tell application "Spotify" to next track"#)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self?.refresh() }
        }
    }

    func previousTrack() {
        bgQueue.async { [weak self] in
            self?.runScript(#"tell application "Spotify" to previous track"#)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self?.refresh() }
        }
    }

    // Spawn osascript as subprocess -- reliable on background threads, no sandbox TCC issues
    @discardableResult
    private func runScript(_ source: String) -> String? {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        proc.arguments = ["-e", source]
        let outPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError = Pipe()
        do {
            try proc.run()
            proc.waitUntilExit()
        } catch { return nil }
        let data = outPipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    deinit { timer?.invalidate() }
}
