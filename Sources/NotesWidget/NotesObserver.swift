import AppKit
import ApplicationServices

/// Watches Notes for selection/focus/window changes and app activation; fires `onChange` on the main thread.
final class NotesObserver {
    var onChange: (() -> Void)?

    private(set) var pid: pid_t?
    private var observer: AXObserver?
    private var workspaceTokens: [NSObjectProtocol] = []

    private static let notifications: [String] = [
        kAXSelectedTextChangedNotification,
        kAXFocusedUIElementChangedNotification,
        kAXFocusedWindowChangedNotification,
        kAXWindowMovedNotification,
        kAXWindowResizedNotification,
        kAXWindowMiniaturizedNotification,
        kAXApplicationHiddenNotification,
        kAXApplicationShownNotification,
    ]

    func start() {
        let center = NSWorkspace.shared.notificationCenter
        let names: [Notification.Name] = [
            NSWorkspace.didActivateApplicationNotification,
            NSWorkspace.didDeactivateApplicationNotification,
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
        ]
        for name in names {
            workspaceTokens.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.reattachIfNeeded()
                self?.onChange?()
            })
        }
        reattachIfNeeded()
    }

    func stop() {
        workspaceTokens.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
        workspaceTokens.removeAll()
        detach()
    }

    private func reattachIfNeeded() {
        let current = NotesApp.running?.processIdentifier
        guard current != pid else { return }
        detach()
        if let current { attach(pid: current) }
    }

    private func attach(pid: pid_t) {
        var observer: AXObserver?
        let callback: AXObserverCallback = { _, _, _, refcon in
            guard let refcon else { return }
            let me = Unmanaged<NotesObserver>.fromOpaque(refcon).takeUnretainedValue()
            DispatchQueue.main.async { me.onChange?() }
        }
        guard AXObserverCreate(pid, callback, &observer) == .success, let observer else { return }

        let app = AXUIElementCreateApplication(pid)
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        for name in Self.notifications {
            AXObserverAddNotification(observer, app, name as CFString, refcon)
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
        self.observer = observer
        self.pid = pid
    }

    private func detach() {
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
        }
        observer = nil
        pid = nil
    }
}
