import FloatingAction
import UIKit

@MainActor
final class InteractivePopReproViewController: UIViewController {
    private let statusLabel = UILabel()

    init() {
        super.init(nibName: nil, bundle: nil)
        title = "Interactive Pop"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureContent()

        if #available(iOS 27.1, tvOS 27.1, visionOS 27.1, *) {
            registerForTraitChanges(UITraitCollection.systemTraitsAffectingVerticalBarEdge) {
                [unowned self] (traitEnvironment: Self, _) in
                updateAdaptiveComposeAction()
            }
        }
        updateAdaptiveComposeAction()
    }

    private func updateAdaptiveComposeAction() {
        let composeAction = UIAction(
            title: "Compose",
            image: UIImage(systemName: "square.and.pencil")
        ) { _ in }
        let menu = UIMenu(children: [
            composeAction,
            UIAction(title: "Drafts", image: UIImage(systemName: "doc.text")) { _ in }
        ])

        let isVerticalToolbar: Bool
        if #available(iOS 27.1, tvOS 27.1, visionOS 27.1, *) {
            isVerticalToolbar = traitCollection.verticalBarEdge != .unspecified
        } else {
            isVerticalToolbar = false
        }

        if isVerticalToolbar {
            floatingItem.trailingItem = nil
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: composeAction.image,
                primaryAction: composeAction,
                menu: menu
            )
        } else {
            let item = FloatingActionItem(
                identifier: "interactive-pop-repro-compose",
                tintColor: .systemBlue,
                style: .prominent,
                action: composeAction,
                menu: menu
            )
            item.title = nil
            floatingItem.trailingItem = item
            navigationItem.rightBarButtonItem = nil
        }

        updateStatusLabel(isVerticalToolbar: isVerticalToolbar)
    }

    private func updateStatusLabel(isVerticalToolbar: Bool) {
        statusLabel.text = isVerticalToolbar
            ? "verticalBarEdge != .unspecified (FAB hidden, bar button shown)"
            : "verticalBarEdge == .unspecified (FAB shown)"
    }

    private func configureContent() {
        let titleLabel = UILabel()
        titleLabel.text = "Interactive Pop Reproduction"
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.font = .preferredFont(forTextStyle: .title3)

        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.font = .monospacedSystemFont(ofSize: 13, weight: .medium)
        statusLabel.textColor = .secondaryLabel

        let detailLabel = UILabel()
        detailLabel.text = "Mirrors DAWN's adaptive compose action: hides the floating action when verticalBarEdge is active, then push a child screen and interactively pop back."
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0
        detailLabel.textColor = .secondaryLabel

        let pushWithoutActionButton = UIButton(type: .system)
        pushWithoutActionButton.configuration = .borderedProminent()
        pushWithoutActionButton.configuration?.title = "Push Screen Without Action"
        pushWithoutActionButton.addAction(
            UIAction(title: "Push Screen Without Action") { [weak self] _ in
                self?.pushDetail(mode: .noAction)
            },
            for: .touchUpInside
        )

        let pushHiddenItemButton = UIButton(type: .system)
        pushHiddenItemButton.configuration = .bordered()
        pushHiddenItemButton.configuration?.title = "Push Screen With Hidden Item"
        pushHiddenItemButton.addAction(
            UIAction(title: "Push Screen With Hidden Item") { [weak self] _ in
                self?.pushDetail(mode: .hiddenItem)
            },
            for: .touchUpInside
        )

        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            statusLabel,
            detailLabel,
            pushWithoutActionButton,
            pushHiddenItemButton
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
    }

    private func pushDetail(mode: InteractivePopReproDetailViewController.Mode) {
        navigationController?.pushViewController(
            InteractivePopReproDetailViewController(mode: mode),
            animated: true
        )
    }
}

@MainActor
final class InteractivePopReproDetailViewController: UIViewController {
    enum Mode {
        case noAction
        case hiddenItem

        var title: String {
            switch self {
            case .noAction:
                "No Action"
            case .hiddenItem:
                "Hidden Item"
            }
        }

        var descriptionText: String {
            switch self {
            case .noAction:
                "floatingItem.trailingItem = nil"
            case .hiddenItem:
                "floatingItem.trailingItem.isHidden = true"
            }
        }
    }

    private let mode: Mode

    init(mode: Mode) {
        self.mode = mode
        super.init(nibName: nil, bundle: nil)
        title = mode.title
        configureFloatingItem()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .secondarySystemBackground
        configureContent()
    }

    private func configureFloatingItem() {
        switch mode {
        case .noAction:
            floatingItem.trailingItem = nil
        case .hiddenItem:
            let item = FloatingActionItem(
                identifier: "interactive-pop-repro-hidden",
                image: UIImage(systemName: "square.and.pencil"),
                isHidden: true
            )
            floatingItem.trailingItem = item
        }
    }

    private func configureContent() {
        let modeLabel = UILabel()
        modeLabel.text = mode.descriptionText
        modeLabel.textAlignment = .center
        modeLabel.numberOfLines = 0
        modeLabel.font = .monospacedSystemFont(ofSize: 15, weight: .medium)

        let instructionLabel = UILabel()
        instructionLabel.text = "Swipe from the left edge to interactively pop back. Hold mid-swipe or cancel back to this screen to reproduce."
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 0
        instructionLabel.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [modeLabel, instructionLabel])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
    }
}
