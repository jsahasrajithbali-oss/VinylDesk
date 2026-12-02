
import SwiftUI
import AppKit
import Combine

@main
struct VinylDeskApp: App {

    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {

    private var widgetWindow: NSWindow?
    private var settingsWindow: NSWindow?

    private var player: NowPlayingController?
    private var settings: SettingsStore?

    private var statusItem: NSStatusItem?

    private var artworkSubscription: AnyCancellable?
    private var settingsSubscription: AnyCancellable?
    private var notificationObserver: NSObjectProtocol?

    private var latestArtwork: NSImage?

    private let savedFrameKey = "VinylDeskWidgetFrame"

    private var desktopLevel: NSWindow.Level {
        NSWindow.Level(
            rawValue: Int(CGWindowLevelForKey(.desktopWindow)) + 1
        )
    }

    // MARK: - Launch

    func applicationDidFinishLaunching(_ notification: Notification) {

        NSApp.setActivationPolicy(.regular)

        let controller = NowPlayingController()
        let preferences = SettingsStore()

        player = controller
        settings = preferences

        let contentView = DesktopWidgetView()
            .environmentObject(controller)
            .environmentObject(preferences)

        let hostingView = NSHostingView(rootView: contentView)

        let dimensions = preferences.widgetDimensions

        let window = NSWindow(
            contentRect: initialFrame(size: dimensions),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        window.contentView = hostingView
        window.level = desktopLevel
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false

        window.collectionBehavior = [
            .canJoinAllSpaces,
            .ignoresCycle
        ]

        window.ignoresMouseEvents = false
        window.isMovableByWindowBackground = false
        window.hidesOnDeactivate = false
        window.delegate = self

        widgetWindow = window

        window.orderFrontRegardless()

        createMenuBarItem()
        observeArtwork()
        observeSettings()
        observeSettingsRequest()

        controller.start()
    }

    // MARK: - Artwork Updates

    private func observeArtwork() {

        guard let player else { return }

        artworkSubscription = player.$track
            .receive(on: DispatchQueue.main)
            .sink { [weak self] track in

                guard let self else { return }

                if let artwork = track.artwork {
                    self.latestArtwork = artwork
                }

                self.updateAppIcons()
            }
    }

    private func updateAppIcons() {

        guard let settings else { return }

        if settings.dynamicDockArtwork,
           let artwork = latestArtwork {

            NSApp.applicationIconImage = resizedArtwork(
                artwork,
                size: 512
            )

        } else if !settings.dynamicDockArtwork {

            NSApp.applicationIconImage = NSImage(
                systemSymbolName: "music.note",
                accessibilityDescription: "VinylDesk"
            )
        }

        if settings.dynamicMenuBarArtwork,
           let artwork = latestArtwork {

            let roundedArtwork = roundedMenuBarArtwork(
                artwork,
                size: settings.menuBarIconSize,
                cornerRadius: settings.menuBarCornerRadius
            )

            statusItem?.button?.image = roundedArtwork
            statusItem?.button?.image?.isTemplate = false

        } else {

            let symbol = NSImage(
                systemSymbolName: "waveform",
                accessibilityDescription: "VinylDesk"
            )

            statusItem?.button?.image = symbol
            statusItem?.button?.image?.isTemplate = true
        }
    }

    private func resizedArtwork(
        _ artwork: NSImage,
        size: CGFloat
    ) -> NSImage {

        let image = NSImage(
            size: NSSize(width: size, height: size)
        )

        image.lockFocus()

        artwork.draw(
            in: NSRect(x: 0, y: 0, width: size, height: size),
            from: .zero,
            operation: .copy,
            fraction: 1
        )

        image.unlockFocus()

        return image
    }

    private func roundedMenuBarArtwork(
        _ artwork: NSImage,
        size: CGFloat,
        cornerRadius: CGFloat
    ) -> NSImage {

        let image = NSImage(
            size: NSSize(width: size, height: size)
        )

        let rect = NSRect(
            x: 0,
            y: 0,
            width: size,
            height: size
        )

        image.lockFocus()

        let path = NSBezierPath(
            roundedRect: rect,
            xRadius: cornerRadius,
            yRadius: cornerRadius
        )

        path.addClip()

        artwork.draw(
            in: rect,
            from: .zero,
            operation: .copy,
            fraction: 1
        )

        image.unlockFocus()

        return image
    }

    // MARK: - Settings Updates

    private func observeSettings() {

        guard let settings else { return }

        settingsSubscription = settings.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in

                DispatchQueue.main.async {
                    self?.applySettings()
                }
            }
    }

    private func applySettings() {

        guard let settings,
              let window = widgetWindow else {
            return
        }

        let size = settings.widgetDimensions

        var frame = window.frame
        frame.size = size

        window.setFrame(
            frame,
            display: true,
            animate: true
        )

        updateAppIcons()
    }

    private func observeSettingsRequest() {

        notificationObserver = NotificationCenter.default.addObserver(
            forName: .openVinylDeskSettings,
            object: nil,
            queue: .main
        ) { [weak self] _ in

            Task { @MainActor in
                self?.openSettings()
            }
        }
    }

    // MARK: - Settings Window

    @objc private func openSettings() {

        guard let settings else { return }

        if let existingWindow = settingsWindow {
            existingWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let settingsView = SettingsView()
            .environmentObject(settings)

        let hostingView = NSHostingView(rootView: settingsView)

        let window = NSWindow(
            contentRect: NSRect(
                x: 0,
                y: 0,
                width: 760,
                height: 560
            ),
            styleMask: [
                .titled,
                .closable,
                .miniaturizable
            ],
            backing: .buffered,
            defer: false
        )

        window.title = "VinylDesk Settings"
        window.contentView = hostingView
        window.center()
        window.isReleasedWhenClosed = false

        settingsWindow = window

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: - Menu Bar

    private func createMenuBarItem() {

        statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength
        )

        let menu = NSMenu()

        let settingsItem = NSMenuItem(
            title: "Settings...",
            action: #selector(openSettings),
            keyEquivalent: ","
        )

        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(NSMenuItem.separator())

        let moveItem = NSMenuItem(
            title: "Move Widget",
            action: #selector(enableMoveMode),
            keyEquivalent: "m"
        )

        moveItem.target = self
        menu.addItem(moveItem)

        let desktopItem = NSMenuItem(
            title: "Return to Desktop",
            action: #selector(enableDesktopMode),
            keyEquivalent: ""
        )

        desktopItem.target = self
        menu.addItem(desktopItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(
            title: "Quit VinylDesk",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )

        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu

        updateAppIcons()
    }

    // MARK: - Widget Modes

    @objc private func enableMoveMode() {

        guard let window = widgetWindow else { return }

        window.level = .normal
        window.ignoresMouseEvents = false
        window.makeKeyAndOrderFront(nil)
    }

    @objc private func enableDesktopMode() {

        guard let window = widgetWindow else { return }

        window.level = desktopLevel
        window.ignoresMouseEvents = false
        window.orderFrontRegardless()
    }

    // MARK: - Position

    private func initialFrame(size: CGSize) -> NSRect {

        if let savedFrame = UserDefaults.standard.string(
            forKey: savedFrameKey
        ) {

            let frame = NSRectFromString(savedFrame)

            if !frame.isEmpty {
                var restoredFrame = frame
                restoredFrame.size = size
                return restoredFrame
            }
        }

        let screen = NSScreen.main?.visibleFrame ?? .zero

        return NSRect(
            x: screen.minX + 24,
            y: screen.maxY - size.height - 24,
            width: size.width,
            height: size.height
        )
    }

    func windowDidMove(_ notification: Notification) {

        guard let window = notification.object as? NSWindow else {
            return
        }

        UserDefaults.standard.set(
            NSStringFromRect(window.frame),
            forKey: savedFrameKey
        )
    }

    // MARK: - App Lifecycle

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(
        _ sender: NSApplication
    ) -> Bool {
        false
    }

    func applicationWillTerminate(_ notification: Notification) {

        artworkSubscription?.cancel()
        settingsSubscription?.cancel()

        if let notificationObserver {
            NotificationCenter.default.removeObserver(
                notificationObserver
            )
        }

        player?.stop()
    }
}
