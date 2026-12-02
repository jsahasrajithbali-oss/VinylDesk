
import SwiftUI
import Combine

@MainActor
final class SettingsStore: ObservableObject {

    private let defaults = UserDefaults.standard

    @Published var widgetSize: String {
        didSet { defaults.set(widgetSize, forKey: "widgetSize") }
    }

    @Published var widgetOpacity: Double {
        didSet { defaults.set(widgetOpacity, forKey: "widgetOpacity") }
    }

    @Published var widgetWidth: Double {
        didSet { defaults.set(widgetWidth, forKey: "widgetWidth") }
    }

    @Published var widgetHeight: Double {
        didSet { defaults.set(widgetHeight, forKey: "widgetHeight") }
    }

    @Published var cornerRadius: Double {
        didSet { defaults.set(cornerRadius, forKey: "cornerRadius") }
    }

    @Published var showShadow: Bool {
        didSet { defaults.set(showShadow, forKey: "showShadow") }
    }

    @Published var showTitle: Bool {
        didSet { defaults.set(showTitle, forKey: "showTitle") }
    }

    @Published var showArtist: Bool {
        didSet { defaults.set(showArtist, forKey: "showArtist") }
    }

    @Published var showAlbum: Bool {
        didSet { defaults.set(showAlbum, forKey: "showAlbum") }
    }

    @Published var showSource: Bool {
        didSet { defaults.set(showSource, forKey: "showSource") }
    }

    @Published var showStatusDot: Bool {
        didSet { defaults.set(showStatusDot, forKey: "showStatusDot") }
    }

    @Published var artworkMode: String {
        didSet { defaults.set(artworkMode, forKey: "artworkMode") }
    }

    @Published var textAlignment: String {
        didSet { defaults.set(textAlignment, forKey: "textAlignment") }
    }

    @Published var gradientStrength: Double {
        didSet { defaults.set(gradientStrength, forKey: "gradientStrength") }
    }

    @Published var menuBarIconSize: Double {
        didSet { defaults.set(menuBarIconSize, forKey: "menuBarIconSize") }
    }

    @Published var menuBarCornerRadius: Double {
        didSet { defaults.set(menuBarCornerRadius, forKey: "menuBarCornerRadius") }
    }

    @Published var dynamicMenuBarArtwork: Bool {
        didSet { defaults.set(dynamicMenuBarArtwork, forKey: "dynamicMenuBarArtwork") }
    }

    @Published var dynamicDockArtwork: Bool {
        didSet { defaults.set(dynamicDockArtwork, forKey: "dynamicDockArtwork") }
    }

    var widgetDimensions: CGSize {
        CGSize(width: widgetWidth, height: widgetHeight)
    }

    func applyPresetSize(_ preset: String) {
        switch preset {
        case "Small":
            widgetWidth = 280
            widgetHeight = 360
        case "Large":
            widgetWidth = 440
            widgetHeight = 560
        default:
            widgetWidth = 360
            widgetHeight = 460
        }
    }

    var horizontalAlignment: HorizontalAlignment {
        switch textAlignment {
        case "Center": return .center
        case "Right": return .trailing
        default: return .leading
        }
    }

    init() {
        let savedWidgetSize = defaults.string(forKey: "widgetSize") ?? "Medium"
        widgetSize = savedWidgetSize

        let presetDimensions: (width: Double, height: Double)
        switch savedWidgetSize {
        case "Small":
            presetDimensions = (280, 360)
        case "Large":
            presetDimensions = (440, 560)
        default:
            presetDimensions = (360, 460)
        }

        widgetWidth = defaults.object(forKey: "widgetWidth") as? Double ?? presetDimensions.width
        widgetHeight = defaults.object(forKey: "widgetHeight") as? Double ?? presetDimensions.height

        widgetOpacity = defaults.object(forKey: "widgetOpacity") as? Double ?? 1.0
        cornerRadius = defaults.object(forKey: "cornerRadius") as? Double ?? 23
        showShadow = defaults.object(forKey: "showShadow") as? Bool ?? true

        showTitle = defaults.object(forKey: "showTitle") as? Bool ?? true
        showArtist = defaults.object(forKey: "showArtist") as? Bool ?? true
        showAlbum = defaults.object(forKey: "showAlbum") as? Bool ?? true
        showSource = defaults.object(forKey: "showSource") as? Bool ?? true
        showStatusDot = defaults.object(forKey: "showStatusDot") as? Bool ?? true

        artworkMode = defaults.string(forKey: "artworkMode") ?? "Fill"
        textAlignment = defaults.string(forKey: "textAlignment") ?? "Left"
        gradientStrength = defaults.object(forKey: "gradientStrength") as? Double ?? 1.0

        menuBarIconSize = defaults.object(forKey: "menuBarIconSize") as? Double ?? 28
        menuBarCornerRadius = defaults.object(forKey: "menuBarCornerRadius") as? Double ?? 7

        dynamicMenuBarArtwork = defaults.object(forKey: "dynamicMenuBarArtwork") as? Bool ?? true
        dynamicDockArtwork = defaults.object(forKey: "dynamicDockArtwork") as? Bool ?? true
    }

    func resetToDefaults() {
        widgetSize = "Medium"
        widgetWidth = 360
        widgetHeight = 460
        widgetOpacity = 1.0
        cornerRadius = 23
        showShadow = true

        showTitle = true
        showArtist = true
        showAlbum = true
        showSource = true
        showStatusDot = true

        artworkMode = "Fill"
        textAlignment = "Left"
        gradientStrength = 1.0

        menuBarIconSize = 28
        menuBarCornerRadius = 7

        dynamicMenuBarArtwork = true
        dynamicDockArtwork = true
    }
}
