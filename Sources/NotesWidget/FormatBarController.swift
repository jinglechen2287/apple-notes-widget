import AppKit
import NotesWidgetCore

/// Ties the Notes observer, selection reader, panel, and dispatcher together.
///
/// Notes' Accessibility notifications are not delivered reliably for every selection change, so the
/// selection is polled while Notes is frontmost; notifications and input events only trigger an early poll.
final class FormatBarController {
    private let preferences: Preferences
    private let observer = NotesObserver()
    private let panel = FloatingBarPanel()
    private var pollTimer: Timer?
    private var trustTimer: Timer?
    private var wasTrusted = false
    private var eventMonitors: [Any] = []

    /// Last selection the bar was positioned for; a change moves or hides the bar.
    private var shownSelection: SelectionSnapshot?
    /// Candidate selection waiting to become stable before the bar is shown.
    private var pendingSelection: SelectionSnapshot?
    private var pendingSince: TimeInterval = 0
    private var lastDecision: BarDecision?
    private var isRunning = false

    private static let pollInterval: TimeInterval = 0.1
    /// The selection must stay unchanged this long before the bar appears (avoids flicker mid-drag).
    private static let settleDelay: TimeInterval = 0.12

    init(preferences: Preferences) {
        self.preferences = preferences
        panel.barView.onAction = { [weak self] action in self?.perform(action) }
        observer.onChange = { [weak self] in self?.poll() }
    }

    func start() {
        isRunning = true
        wasTrusted = AccessibilityPermission.isGranted
        Log.bar.notice("start: trusted=\(self.wasTrusted) notesRunning=\(NotesApp.running != nil)")
        observer.start()
        Log.bar.notice("observer attached to pid \(self.observer.pid ?? -1)")
        // AX observers registered before the user grants access never deliver; re-attach once granted.
        let trust = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in self?.checkTrust() }
        RunLoop.main.add(trust, forMode: .common)
        trustTimer = trust
        let timer = Timer(timeInterval: Self.pollInterval, repeats: true) { [weak self] _ in self?.poll() }
        timer.tolerance = 0.02
        RunLoop.main.add(timer, forMode: .common)
        pollTimer = timer

        // Input in other apps: react right away instead of waiting for the next tick.
        let events: NSEvent.EventTypeMask = [.leftMouseDown, .leftMouseUp, .leftMouseDragged, .keyUp, .scrollWheel]
        if let monitor = NSEvent.addGlobalMonitorForEvents(matching: events, handler: { [weak self] _ in self?.poll() }) {
            eventMonitors.append(monitor)
        }
    }

    func stop() {
        isRunning = false
        observer.stop()
        pollTimer?.invalidate()
        pollTimer = nil
        trustTimer?.invalidate()
        trustTimer = nil
        eventMonitors.forEach(NSEvent.removeMonitor)
        eventMonitors.removeAll()
        hide()
    }

    func refreshNow() { poll() }

    var onTrustChanged: ((Bool) -> Void)?

    private func checkTrust() {
        let trusted = AccessibilityPermission.isGranted
        guard trusted != wasTrusted else { return }
        wasTrusted = trusted
        Log.bar.notice("accessibility trust changed: \(trusted)")
        observer.stop()
        if trusted { observer.start() }
        onTrustChanged?(trusted)
    }

    private func poll() {
        guard isRunning else { return }   // delayed polls scheduled before stop() must not resurface the bar
        let frontmost = NotesApp.isFrontmost
        let selection = frontmost ? observer.pid.flatMap { SelectionReader(pid: $0).read() } : nil
        // A press on the bar itself must not hide it before the button's action fires.
        let pressedOutsidePanel = NSEvent.pressedMouseButtons & 1 != 0
            && !(panel.isVisible && panel.frame.contains(NSEvent.mouseLocation))
        let mouseDown = pressedOutsidePanel

        let decision = BarState.decide(
            enabled: preferences.isEnabled,
            notesFrontmost: frontmost,
            mouseButtonDown: mouseDown,
            selection: selection
        )

        if decision != lastDecision {
            Log.bar.notice("poll: frontmost=\(frontmost) mouseDown=\(mouseDown) pid=\(self.observer.pid ?? -1) selection=\(selection.map { "len=\($0.length) bounds=\(String(describing: $0.bounds))" } ?? "nil", privacy: .public) -> \(String(describing: decision), privacy: .public)")
            lastDecision = decision
        }

        switch decision {
        case .hide:
            pendingSelection = nil
            hide()
        case .show(let bounds):
            guard let selection else { return }
            if selection == shownSelection { return }          // unchanged, bar already in place
            if panel.isVisible {                                 // selection changed while shown: follow it
                show(selection, near: bounds)
                return
            }
            let now = ProcessInfo.processInfo.systemUptime
            if selection != pendingSelection {
                pendingSelection = selection
                pendingSince = now
                DispatchQueue.main.asyncAfter(deadline: .now() + Self.settleDelay + 0.01) { [weak self] in self?.poll() }
                return
            }
            if now - pendingSince >= Self.settleDelay {
                show(selection, near: bounds)
            }
        }
    }

    private func show(_ selection: SelectionSnapshot, near bounds: CGRect) {
        shownSelection = selection
        pendingSelection = nil
        panel.show(near: bounds)
    }

    private func hide() {
        shownSelection = nil
        panel.hide()
    }

    private func perform(_ action: FormatAction) {
        guard let pid = observer.pid else { return }
        CommandDispatcher(pid: pid).perform(action)
        // Add Link opens a sheet; hide until the selection settles again.
        if action == .addLink { hide() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in self?.poll() }
    }
}
