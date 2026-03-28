import SwiftUI

struct PlayerView: View {

    @ObservedObject var spotify: SpotifyManager

    var body: some View {
        VStack(spacing: 14) {

            // top row: album art + track title + artist
            HStack(spacing: 12) {
                albumArt

                VStack(alignment: .leading, spacing: 3) {
                    Text(spotify.trackName)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Text(spotify.artistName)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()
            }

            // playback controls: previous | play-pause | next
            HStack(spacing: 28) {
                Spacer()
                controlButton("backward.fill", size: 15) { spotify.previousTrack() }
                controlButton(spotify.isPlaying ? "pause.fill" : "play.fill", size: 20) { spotify.playPause() }
                controlButton("forward.fill", size: 15) { spotify.nextTrack() }
                Spacer()
            }
        }
        .padding(16)
        .frame(width: 300)
    }

    // album artwork fetched from Spotify CDN
    var albumArt: some View {
        AsyncImage(url: URL(string: spotify.albumArtURL)) { phase in
            if let image = phase.image {
                image.resizable().aspectRatio(contentMode: .fill)
            } else {
                // placeholder while loading or when unavailable
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.secondary.opacity(0.15))
                    .overlay(Image(systemName: "music.note").foregroundStyle(.secondary))
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // reusable plain icon button for transport controls
    func controlButton(_ icon: String, size: CGFloat = 16, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size, weight: .medium))
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
