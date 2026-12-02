
import Foundation
import AppKit
import Combine

struct Track: Equatable {
    var title: String
    var artist: String
    var album: String
    var source: String
    var isPlaying: Bool
    var artwork: NSImage?
}

@MainActor
final class NowPlayingController: ObservableObject {

    @Published private(set) var track = Track(
        title: "Nothing playing",
        artist: "Play music to get started",
        album: "",
        source: "Waiting for Apple Music",
        isPlaying: false,
        artwork: nil
    )

    private var pollingTask: Task<Void, Never>?

    private var cachedArtworkKey: String?
    private var cachedArtwork: NSImage?

    // MARK: - Start Monitoring

    func start() {
        guard pollingTask == nil else { return }

        refresh()

        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))

                guard !Task.isCancelled else { break }

                self?.refresh()
            }
        }
    }

    // MARK: - Stop Monitoring

    func stop() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    // MARK: - Check Apple Music

    private func isMusicRunning() -> Bool {
        !NSRunningApplication.runningApplications(
            withBundleIdentifier: "com.apple.Music"
        ).isEmpty
    }

    // MARK: - Refresh Track Information

    func refresh() {

        guard isMusicRunning() else {
            track = Track(
                title: "Nothing playing",
                artist: "Open Apple Music to get started",
                album: "",
                source: "Apple Music unavailable",
                isPlaying: false,
                artwork: nil
            )

            return
        }

        let script = """
        tell application id "com.apple.Music"
            set currentState to player state as text

            if currentState is "playing" or currentState is "paused" then
                set trackTitle to name of current track
                set trackArtist to artist of current track
                set trackAlbum to album of current track

                return trackTitle & "||" & trackArtist & "||" & trackAlbum & "||" & currentState
            else
                return ""
            end if
        end tell
        """

        guard let result = runAppleScript(script)?.stringValue,
              !result.isEmpty else {

            track = Track(
                title: "Nothing playing",
                artist: "Play something in Apple Music",
                album: "",
                source: "Apple Music",
                isPlaying: false,
                artwork: nil
            )

            return
        }

        let parts = result.components(separatedBy: "||")

        guard parts.count >= 4 else {
            print("VINYLDESK: Invalid track information: \(result)")
            return
        }

        let title = parts[0]
        let artist = parts[1]
        let album = parts[2]

        let playbackState = parts[3].lowercased()
        let isPlaying = playbackState == "playing"

        let artworkKey = "\(title)||\(artist)||\(album)"

        let artwork = retrieveArtwork(for: artworkKey)

        track = Track(
            title: title,
            artist: artist,
            album: album,
            source: "Apple Music",
            isPlaying: isPlaying,
            artwork: artwork
        )

        print("VINYLDESK: \(title) — \(artist)")
        print("VINYLDESK: Playback state = \(playbackState)")
        print("VINYLDESK: Artwork available: \(artwork != nil)")
    }

    // MARK: - Retrieve Original Artwork

    private func retrieveArtwork(for key: String) -> NSImage? {

        if cachedArtworkKey == key, let cachedArtwork {
            return cachedArtwork
        }

        let script = """
        tell application id "com.apple.Music"
            if (count of artworks of current track) > 0 then
                return data of artwork 1 of current track
            else
                return missing value
            end if
        end tell
        """

        guard let descriptor = runAppleScript(script) else {
            print("VINYLDESK ARTWORK: No descriptor returned.")
            return nil
        }

        let jpegType: DescType = 0x4A504547
        let pngType: DescType = 0x504E4720
        let tiffType: DescType = 0x54494646

        let imageType = descriptor.descriptorType

        print("VINYLDESK ARTWORK: Descriptor type = \(imageType)")

        guard imageType == jpegType ||
              imageType == pngType ||
              imageType == tiffType ||
              imageType == typeData else {

            print("VINYLDESK ARTWORK: Unsupported descriptor type.")
            return nil
        }

        let imageData = descriptor.data

        guard !imageData.isEmpty else {
            print("VINYLDESK ARTWORK: Image data is empty.")
            return nil
        }

        guard let image = NSImage(data: imageData) else {
            print("VINYLDESK ARTWORK: Failed to decode image.")
            return nil
        }

        cachedArtworkKey = key
        cachedArtwork = image

        print("VINYLDESK ARTWORK: Original artwork retrieved!")

        return image
    }

    // MARK: - Playback Controls

    func togglePlayback() {
        executeMusicCommand("playpause")
    }

    func next() {
        executeMusicCommand("next track")
    }

    func previous() {
        executeMusicCommand("previous track")
    }

    private func executeMusicCommand(_ command: String) {

        guard isMusicRunning() else {
            print("VINYLDESK: Apple Music is not running.")
            return
        }

        let script = """
        tell application id "com.apple.Music"
            \(command)
        end tell
        """

        _ = runAppleScript(script)

        refresh()
    }

    // MARK: - AppleScript Runner

    private func runAppleScript(
        _ source: String
    ) -> NSAppleEventDescriptor? {

        guard let script = NSAppleScript(source: source) else {
            print("VINYLDESK ERROR: Could not create AppleScript.")
            return nil
        }

        var error: NSDictionary?

        let result = script.executeAndReturnError(&error)

        if let error {
            print("VINYLDESK ERROR: \(error)")
            return nil
        }

        return result
    }
}
