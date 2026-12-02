
import SwiftUI
import AppKit

struct DesktopWidgetView: View {

    @EnvironmentObject private var player: NowPlayingController
    @EnvironmentObject private var settings: SettingsStore

    private var widgetWidth: CGFloat {
        settings.widgetDimensions.width
    }

    private var widgetHeight: CGFloat {
        settings.widgetDimensions.height
    }

    private var statusColor: Color {
        if player.track.source == "Apple Music" {
            return player.track.isPlaying ? .green : .gray
        }

        return .red
    }

    private var gradient: LinearGradient {
        let strength = settings.gradientStrength

        return LinearGradient(
            stops: [
                .init(color: .clear, location: 0.30),
                .init(color: .black.opacity(0.04 * strength), location: 0.43),
                .init(color: .black.opacity(0.16 * strength), location: 0.57),
                .init(color: .black.opacity(0.42 * strength), location: 0.72),
                .init(color: .black.opacity(0.76 * strength), location: 0.88),
                .init(color: .black.opacity(0.88 * strength), location: 1.0)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var body: some View {

        ZStack(alignment: .bottomLeading) {

            // Album artwork
            Group {
                if let image = player.track.artwork {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(
                            contentMode: settings.artworkMode == "Fit"
                            ? .fit
                            : .fill
                        )
                        .frame(
                            width: widgetWidth,
                            height: widgetHeight
                        )
                        .background(Color.black)
                } else {
                    ZStack {
                        LinearGradient(
                            colors: [.gray.opacity(0.7), .black],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Image(systemName: "music.note")
                            .font(.system(size: 65, weight: .light))
                            .foregroundStyle(.white.opacity(0.25))
                    }
                    .frame(width: widgetWidth, height: widgetHeight)
                }
            }
            .frame(width: widgetWidth, height: widgetHeight)
            .clipped()

            // Cinematic gradient
            gradient

            // Song information
            VStack(alignment: settings.horizontalAlignment, spacing: 7) {

                Spacer()

                if settings.showSource || settings.showStatusDot {
                    HStack(spacing: 8) {

                        if settings.showStatusDot {
                            Circle()
                                .fill(statusColor)
                                .frame(width: 8, height: 8)
                                .shadow(
                                    color: statusColor.opacity(0.7),
                                    radius: player.track.isPlaying ? 5 : 0
                                )
                        }

                        if settings.showSource {
                            Text(player.track.source.uppercased())
                                .font(.system(size: 10, weight: .bold))
                                .tracking(1.4)
                                .foregroundStyle(.white.opacity(0.9))
                        }
                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: stackAlignment
                    )
                }

                if settings.showTitle && !player.track.title.isEmpty {
                    Text(player.track.title)
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(
                            maxWidth: .infinity,
                            alignment: textFrameAlignment
                        )
                }

                if settings.showArtist && !player.track.artist.isEmpty {
                    Text(player.track.artist)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(1)
                        .frame(
                            maxWidth: .infinity,
                            alignment: textFrameAlignment
                        )
                }

                if settings.showAlbum && !player.track.album.isEmpty {
                    Text(player.track.album)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                        .frame(
                            maxWidth: .infinity,
                            alignment: textFrameAlignment
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 21)
        }
        .frame(width: widgetWidth, height: widgetHeight)
        .clipShape(
            RoundedRectangle(
                cornerRadius: settings.cornerRadius,
                style: .continuous
            )
        )
        .compositingGroup()
        .opacity(settings.widgetOpacity)
        .shadow(
            color: .black.opacity(settings.showShadow ? 0.28 : 0),
            radius: settings.showShadow ? 18 : 0,
            x: 0,
            y: settings.showShadow ? 9 : 0
        )
        .overlay(alignment: .top) {
            WindowDragHandle()
                .frame(width: widgetWidth, height: 32)
        }
        .contextMenu {
            Button("Refresh") {
                player.refresh()
            }

            Divider()

            Button("Settings") {
                NotificationCenter.default.post(
                    name: .openVinylDeskSettings,
                    object: nil
                )
            }

            Button("Quit VinylDesk") {
                NSApplication.shared.terminate(nil)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: settings.widgetWidth)
        .animation(.easeInOut(duration: 0.2), value: settings.widgetHeight)
        .animation(.easeInOut(duration: 0.2), value: settings.cornerRadius)
        .animation(.easeInOut(duration: 0.2), value: settings.widgetOpacity)
    }

    private var textFrameAlignment: Alignment {
        switch settings.textAlignment {
        case "Center": return .center
        case "Right": return .trailing
        default: return .leading
        }
    }

    private var stackAlignment: Alignment {
        switch settings.textAlignment {
        case "Center": return .center
        case "Right": return .trailing
        default: return .leading
        }
    }
}

// MARK: - Drag Handle

struct WindowDragHandle: NSViewRepresentable {

    func makeNSView(context: Context) -> NSView {
        ManualDragView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

private final class ManualDragView: NSView {

    private var dragOffset = NSPoint.zero

    override func hitTest(_ point: NSPoint) -> NSView? {
        return self
    }

    override func mouseDown(with event: NSEvent) {
        guard let window else { return }

        let screenPoint = window.convertPoint(
            toScreen: event.locationInWindow
        )

        dragOffset = NSPoint(
            x: screenPoint.x - window.frame.origin.x,
            y: screenPoint.y - window.frame.origin.y
        )
    }

    override func mouseDragged(with event: NSEvent) {
        guard let window else { return }

        let mouseLocation = NSEvent.mouseLocation

        window.setFrameOrigin(
            NSPoint(
                x: mouseLocation.x - dragOffset.x,
                y: mouseLocation.y - dragOffset.y
            )
        )
    }
}

extension Notification.Name {
    static let openVinylDeskSettings =
        Notification.Name("openVinylDeskSettings")
}
