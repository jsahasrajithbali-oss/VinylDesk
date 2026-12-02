
import SwiftUI

private enum SettingsSection: String, CaseIterable, Identifiable {
    case appearance = "Appearance"
    case music = "Music"
    case artwork = "Artwork"
    case behaviour = "Behaviour"
    case icons = "Menu Bar & Dock"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .appearance: return "paintbrush"
        case .music: return "music.note"
        case .artwork: return "photo"
        case .behaviour: return "gearshape"
        case .icons: return "menubar.rectangle"
        }
    }
}

struct SettingsView: View {

    @EnvironmentObject private var settings: SettingsStore
    @State private var selection: SettingsSection = .appearance

    var body: some View {
        HStack(spacing: 0) {

            // Sidebar
            VStack(alignment: .leading, spacing: 8) {
                Text("VinylDesk")
                    .font(.system(size: 22, weight: .bold))
                    .padding(.horizontal, 12)
                    .padding(.top, 22)
                    .padding(.bottom, 12)

                ForEach(SettingsSection.allCases) { section in
                    Button {
                        selection = section
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: section.symbol)
                                .frame(width: 20)

                            Text(section.rawValue)

                            Spacer()
                        }
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 9)
                        .background(
                            selection == section
                            ? Color.accentColor.opacity(0.15)
                            : Color.clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                Text("VinylDesk")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(12)
            }
            .padding(10)
            .frame(width: 185)
            .background(Color(nsColor: .controlBackgroundColor))

            Divider()

            // Settings content
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    switch selection {
                    case .appearance:
                        appearanceSettings
                    case .music:
                        musicSettings
                    case .artwork:
                        artworkSettings
                    case .behaviour:
                        behaviourSettings
                    case .icons:
                        iconSettings
                    }

                    Divider()

                    Button("Reset All Settings") {
                        settings.resetToDefaults()
                    }
                    .foregroundStyle(.red)
                }
                .padding(30)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minWidth: 440, minHeight: 480)
        }
        .frame(minWidth: 650, minHeight: 500)
    }

    // MARK: Appearance

    private var appearanceSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            pageTitle("Appearance", subtitle: "Customize the size and appearance of your widget.")

            settingGroup("Widget Size") {
                Picker("Size", selection: $settings.widgetSize) {
                    Text("Small").tag("Small")
                    Text("Medium").tag("Medium")
                    Text("Large").tag("Large")
                }
                .pickerStyle(.segmented)
                .onChange(of: settings.widgetSize) { _, newValue in
                    settings.applyPresetSize(newValue)
                }

                valueSlider(
                    "Width",
                    value: $settings.widgetWidth,
                    range: 220...700,
                    format: "%.0f pt"
                )

                valueSlider(
                    "Height",
                    value: $settings.widgetHeight,
                    range: 280...900,
                    format: "%.0f pt"
                )

                Text("Adjust width and height independently. Changes apply immediately.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            settingGroup("Transparency") {
                valueSlider(
                    "Widget Opacity",
                    value: $settings.widgetOpacity,
                    range: 0.3...1.0,
                    format: "%.0f%%",
                    multiplier: 100
                )
            }

            settingGroup("Shape") {
                valueSlider(
                    "Corner Radius",
                    value: $settings.cornerRadius,
                    range: 0...45,
                    format: "%.0f pt"
                )

                Toggle("Show soft shadow", isOn: $settings.showShadow)
            }
        }
    }

    // MARK: Music

    private var musicSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            pageTitle("Music", subtitle: "Choose which music details appear on your widget.")

            settingGroup("Now Playing Information") {
                Toggle("Song title", isOn: $settings.showTitle)
                Toggle("Artist name", isOn: $settings.showArtist)
                Toggle("Album name", isOn: $settings.showAlbum)
            }

            settingGroup("Playback Information") {
                Toggle("Music source label", isOn: $settings.showSource)
                Toggle("Playback status indicator", isOn: $settings.showStatusDot)
            }
        }
    }

    // MARK: Artwork

    private var artworkSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            pageTitle("Artwork", subtitle: "Control how album artwork and text appear.")

            settingGroup("Artwork Display") {
                Picker("Artwork scaling", selection: $settings.artworkMode) {
                    Text("Fill").tag("Fill")
                    Text("Fit").tag("Fit")
                }
                .pickerStyle(.segmented)
            }

            settingGroup("Text") {
                Picker("Text alignment", selection: $settings.textAlignment) {
                    Text("Left").tag("Left")
                    Text("Center").tag("Center")
                    Text("Right").tag("Right")
                }
                .pickerStyle(.segmented)
            }

            settingGroup("Gradient") {
                valueSlider(
                    "Gradient Darkness",
                    value: $settings.gradientStrength,
                    range: 0...1.5,
                    format: "%.0f%%",
                    multiplier: 100
                )
            }
        }
    }

    // MARK: Behaviour

    private var behaviourSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            pageTitle("Behaviour", subtitle: "Control how VinylDesk behaves on your desktop.")

            settingGroup("Desktop Widget") {
                Label(
                    "Your widget position is saved automatically.",
                    systemImage: "checkmark.circle"
                )
                .foregroundStyle(.secondary)

                Label(
                    "Use Move Widget in the menu bar to reposition it.",
                    systemImage: "arrow.up.and.down.and.arrow.left.and.right"
                )
                .foregroundStyle(.secondary)

                Label(
                    "Use Return to Desktop when you're finished moving it.",
                    systemImage: "desktopcomputer"
                )
                .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: Menu Bar and Dock

    private var iconSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            pageTitle("Menu Bar & Dock", subtitle: "Customize your app icons.")

            settingGroup("Dynamic Artwork") {
                Toggle(
                    "Update menu bar icon with album artwork",
                    isOn: $settings.dynamicMenuBarArtwork
                )

                Toggle(
                    "Update Dock icon with album artwork",
                    isOn: $settings.dynamicDockArtwork
                )
            }

            settingGroup("Menu Bar Icon") {
                valueSlider(
                    "Icon Size",
                    value: $settings.menuBarIconSize,
                    range: 16...32,
                    format: "%.0f pt"
                )

                valueSlider(
                    "Corner Radius",
                    value: $settings.menuBarCornerRadius,
                    range: 0...14,
                    format: "%.0f pt"
                )
            }
        }
    }

    // MARK: Reusable Components

    private func pageTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 27, weight: .bold))

            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
    }

    private func settingGroup<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(1)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 13) {
                content()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func valueSlider(
        _ title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        format: String,
        multiplier: Double = 1
    ) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(title)
                Spacer()
                Text(String(
                    format: format,
                    value.wrappedValue * multiplier
                ))
                .foregroundStyle(.secondary)
                .monospacedDigit()
            }

            Slider(value: value, in: range)
        }
    }
}
