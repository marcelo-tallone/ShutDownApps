import AppKit
import Foundation

// ═══════════════════════════════════════════════════════════════
// MARK: - App Delegate
// ═══════════════════════════════════════════════════════════════

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "power", accessibilityDescription: "ShutDownApps")
            button.image?.size = NSSize(width: 16, height: 16)
        }

        buildMenu()
    }

    private func buildMenu() {
        let menu = NSMenu()

        let closeAll = NSMenuItem(title: "Cerrar todas las apps", action: #selector(closeAllApps), keyEquivalent: "")
        closeAll.target = self
        closeAll.image = NSImage(systemSymbolName: "xmark.circle", accessibilityDescription: nil)
        menu.addItem(closeAll)

        menu.addItem(.separator())

        let closeOthers = NSMenuItem(title: "Cerrar todas excepto la actual", action: #selector(closeAllExceptFrontmost), keyEquivalent: "")
        closeOthers.target = self
        closeOthers.image = NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: nil)
        menu.addItem(closeOthers)

        menu.addItem(.separator())

        // List running apps submenu
        let listItem = NSMenuItem(title: "Apps abiertas", action: nil, keyEquivalent: "")
        listItem.image = NSImage(systemSymbolName: "list.bullet", accessibilityDescription: nil)
        let listSubmenu = NSMenu()
        listItem.submenu = listSubmenu
        menu.addItem(listItem)

        menu.addItem(.separator())

        let about = NSMenuItem(title: "Acerca de ShutDownApps", action: #selector(showAbout), keyEquivalent: "")
        about.target = self
        menu.addItem(about)

        let quit = NSMenuItem(title: "Salir de ShutDownApps", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)

        menu.delegate = self
        statusItem.menu = menu
    }

    // MARK: - Actions

    @objc private func closeAllApps() {
        let alert = NSAlert()
        alert.messageText = "Cerrar todas las aplicaciones"
        alert.informativeText = "Se van a cerrar todas las aplicaciones abiertas. Cada una te pedirá confirmación si tiene cambios sin guardar."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Cerrar todas")
        alert.addButton(withTitle: "Cancelar")

        if alert.runModal() == .alertFirstButtonReturn {
            performCloseAll(excludeFrontmost: false)
        }
    }

    @objc private func closeAllExceptFrontmost() {
        let frontApp = NSWorkspace.shared.frontmostApplication
        let alert = NSAlert()
        alert.messageText = "Cerrar todas excepto \(frontApp?.localizedName ?? "la actual")"
        alert.informativeText = "Se van a cerrar todas las aplicaciones abiertas excepto \(frontApp?.localizedName ?? "la aplicación actual")."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Cerrar")
        alert.addButton(withTitle: "Cancelar")

        if alert.runModal() == .alertFirstButtonReturn {
            performCloseAll(excludeFrontmost: true)
        }
    }

    private func performCloseAll(excludeFrontmost: Bool) {
        let workspace = NSWorkspace.shared
        let frontApp = workspace.frontmostApplication
        let runningApps = workspace.runningApplications

        // Apps to skip: ourselves, Finder, and system apps
        let myBundleID = Bundle.main.bundleIdentifier ?? "com.user.shutdownapps"
        let skipBundleIDs: Set<String> = [
            myBundleID,
            "com.apple.finder",
            "com.apple.loginwindow",
            "com.apple.dock",
            "com.apple.SystemUIServer",
            "com.apple.WindowManager",
            "com.apple.controlcenter",
            "com.apple.notificationcenterui",
        ]

        var closedCount = 0

        for app in runningApps {
            // Only close regular apps (not background daemons)
            guard app.activationPolicy == .regular else { continue }

            // Skip system apps
            if let bundleID = app.bundleIdentifier, skipBundleIDs.contains(bundleID) { continue }

            // Skip frontmost if requested
            if excludeFrontmost, let front = frontApp,
               app.processIdentifier == front.processIdentifier { continue }

            // Terminate gracefully - this sends the equivalent of Cmd+Q
            // The app will show its own save dialogs if needed
            app.terminate()
            closedCount += 1
        }

        // Show notification
        showNotification(closedCount: closedCount)
    }

    private func showNotification(closedCount: Int) {
        let notification = NSUserNotification()
        notification.title = "ShutDownApps"
        if closedCount == 0 {
            notification.informativeText = "No hay aplicaciones para cerrar"
        } else {
            notification.informativeText = "Se enviaron \(closedCount) solicitudes de cierre"
        }
        NSUserNotificationCenter.default.deliver(notification)
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "ShutDownApps v1.0"
        alert.informativeText = "Cierra todas las aplicaciones abiertas de tu Mac de una sola vez.\n\nCada aplicación recibirá una solicitud de cierre normal, respetando sus diálogos de confirmación."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc private func closeSpecificApp(_ sender: NSMenuItem) {
        guard let app = sender.representedObject as? NSRunningApplication else { return }
        app.terminate()
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Menu Delegate (refresh app list on open)
// ═══════════════════════════════════════════════════════════════

extension AppDelegate: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {
        // Find the "Apps abiertas" submenu and refresh it
        for item in menu.items {
            if item.title == "Apps abiertas", let submenu = item.submenu {
                refreshAppList(submenu)
                break
            }
        }
    }

    private func refreshAppList(_ submenu: NSMenu) {
        submenu.removeAllItems()

        let workspace = NSWorkspace.shared
        let myBundleID = Bundle.main.bundleIdentifier ?? "com.user.shutdownapps"
        let skipBundleIDs: Set<String> = [
            myBundleID,
            "com.apple.finder",
            "com.apple.loginwindow",
            "com.apple.dock",
            "com.apple.SystemUIServer",
            "com.apple.WindowManager",
            "com.apple.controlcenter",
            "com.apple.notificationcenterui",
        ]

        let apps = workspace.runningApplications
            .filter { $0.activationPolicy == .regular }
            .filter { !skipBundleIDs.contains($0.bundleIdentifier ?? "") }
            .sorted { ($0.localizedName ?? "") < ($1.localizedName ?? "") }

        if apps.isEmpty {
            let empty = NSMenuItem(title: "No hay apps abiertas", action: nil, keyEquivalent: "")
            empty.isEnabled = false
            submenu.addItem(empty)
            return
        }

        let header = NSMenuItem(title: "\(apps.count) app(s) abierta(s)", action: nil, keyEquivalent: "")
        header.isEnabled = false
        submenu.addItem(header)
        submenu.addItem(.separator())

        for app in apps {
            let name = app.localizedName ?? "Desconocida"
            let item = NSMenuItem(title: "Cerrar \(name)", action: #selector(closeSpecificApp(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = app
            if let icon = app.icon {
                icon.size = NSSize(width: 16, height: 16)
                item.image = icon
            }
            submenu.addItem(item)
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Entry Point
// ═══════════════════════════════════════════════════════════════

var appDelegate = AppDelegate()
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.delegate = appDelegate
NSApplication.shared.run()
