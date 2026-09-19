import AppKit
import NotesWidgetCore

/// Popover-material background with continuous rounded corners and a hairline border, matching Notes' Format popover.
final class FormatBarBackgroundView: NSVisualEffectView {
    override init(frame: NSRect) {
        super.init(frame: frame)
        material = .popover
        blendingMode = .behindWindow
        state = .active
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.cornerCurve = .continuous
        layer?.masksToBounds = true
        layer?.borderWidth = 0.5
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func updateLayer() {
        super.updateLayer()
        layer?.borderColor = NSColor.separatorColor.cgColor
    }
}

/// The row of formatting buttons: flat, with a soft rounded fill on hover (see `HoverButton`).
final class FormatBarView: NSView {
    var onAction: ((FormatAction) -> Void)?

    private let background = FormatBarBackgroundView(frame: .zero)
    private let stack = NSStackView()
    private var buttons: [FormatAction: NSButton] = [:]
    private var paragraphMenu: NSMenu?

    private static let buttonSize = NSSize(width: 28, height: 24)
    private static let symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 13, weight: .medium)

    override init(frame: NSRect) {
        super.init(frame: frame)
        build()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func build() {
        background.translatesAutoresizingMaskIntoConstraints = false
        addSubview(background)

        stack.orientation = .horizontal
        stack.spacing = 4
        stack.alignment = .centerY
        stack.edgeInsets = NSEdgeInsets(top: 6, left: 6, bottom: 6, right: 6)
        stack.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(stack)

        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: leadingAnchor),
            background.trailingAnchor.constraint(equalTo: trailingAnchor),
            background.topAnchor.constraint(equalTo: topAnchor),
            background.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: background.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: background.trailingAnchor),
            stack.topAnchor.constraint(equalTo: background.topAnchor),
            stack.bottomAnchor.constraint(equalTo: background.bottomAnchor),
        ])

        for (index, group) in BarLayout.groups.enumerated() {
            if index > 0 { stack.addArrangedSubview(makeSeparator()) }
            for item in group {
                switch item {
                case .button(let action):
                    stack.addArrangedSubview(makeButton(for: action))
                case .paragraphStyleMenu(let styles):
                    stack.addArrangedSubview(makeParagraphStyleButton(styles: styles))
                }
            }
        }
    }

    private func makeButton(for action: FormatAction) -> NSButton {
        let image = NSImage(systemSymbolName: action.symbolName, accessibilityDescription: action.title)?
            .withSymbolConfiguration(Self.symbolConfiguration)
        let button = HoverButton(image: image ?? NSImage(), target: self, action: #selector(buttonPressed(_:)))
        configure(button)
        button.toolTip = action.tooltip
        button.tag = FormatAction.allCases.firstIndex(of: action) ?? 0
        buttons[action] = button
        return button
    }

    /// "Aa ▾" pull-down whose items are rendered in their own paragraph style, like Notes' Format popover.
    private func makeParagraphStyleButton(styles: [FormatAction]) -> NSButton {
        let button = HoverButton(title: "Aa", target: self, action: #selector(paragraphStylePressed(_:)))
        configure(button, fixedWidth: false)
        button.font = .systemFont(ofSize: 13, weight: .medium)
        button.image = NSImage(systemSymbolName: "chevron.down", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 8, weight: .bold))
        button.imagePosition = .imageTrailing
        button.imageHugsTitle = true
        button.toolTip = "Paragraph Style"
        button.widthAnchor.constraint(greaterThanOrEqualToConstant: Self.buttonSize.width).isActive = true

        let menu = NSMenu()
        for style in styles {
            let item = NSMenuItem(title: style.title, action: #selector(menuItemPressed(_:)), keyEquivalent: "")
            item.target = self
            item.attributedTitle = NSAttributedString(string: style.title, attributes: [.font: Self.font(for: style)])
            item.tag = FormatAction.allCases.firstIndex(of: style) ?? 0
            menu.addItem(item)
        }
        paragraphMenu = menu
        return button
    }

    private static func font(for style: FormatAction) -> NSFont {
        switch style {
        case .title: return .systemFont(ofSize: 17, weight: .bold)
        case .heading: return .systemFont(ofSize: 15, weight: .bold)
        case .subheading: return .systemFont(ofSize: 13, weight: .semibold)
        case .monostyled: return .monospacedSystemFont(ofSize: 13, weight: .regular)
        default: return .systemFont(ofSize: 13)
        }
    }

    private func configure(_ button: NSButton, fixedWidth: Bool = true) {
        button.isBordered = false
        button.contentTintColor = .labelColor            // the panel is never key; keep glyphs at full contrast
        button.imageScaling = .scaleProportionallyDown
        button.setButtonType(.momentaryPushIn)
        button.focusRingType = .none
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(equalToConstant: Self.buttonSize.height).isActive = true
        if fixedWidth {
            button.widthAnchor.constraint(equalToConstant: Self.buttonSize.width).isActive = true
        }
    }

    private func makeSeparator() -> NSView {
        let box = NSBox()
        box.boxType = .separator
        box.translatesAutoresizingMaskIntoConstraints = false
        box.widthAnchor.constraint(equalToConstant: 1).isActive = true
        box.heightAnchor.constraint(equalToConstant: 16).isActive = true
        return box
    }

    @objc private func buttonPressed(_ sender: NSButton) {
        onAction?(FormatAction.allCases[sender.tag])
    }

    @objc private func paragraphStylePressed(_ sender: NSButton) {
        guard let menu = paragraphMenu else { return }
        let origin = NSPoint(x: 0, y: sender.bounds.minY - 4)
        menu.popUp(positioning: nil, at: origin, in: sender)
    }

    @objc private func menuItemPressed(_ sender: NSMenuItem) {
        onAction?(FormatAction.allCases[sender.tag])
    }
}
