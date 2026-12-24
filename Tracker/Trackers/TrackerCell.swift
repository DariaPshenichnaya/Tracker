import UIKit

final class TrackerCell: UICollectionViewCell {
    static let identifier = "TrackerCell"
    var onToggle: (() -> Void)?

    private let card = UIView()
    private let emoji = UILabel()
    private let name = UILabel()
    private let countLabel = UILabel()
    private let button = UIButton(type: .custom)
    private let circle = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        card.layer.cornerRadius = 16
        emoji.font = .systemFont(ofSize: 16)
        emoji.textAlignment = .center
        emoji.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        emoji.layer.cornerRadius = 12
        emoji.clipsToBounds = true
        name.font = .systemFont(ofSize: 12, weight: .medium)
        name.textColor = .white
        name.numberOfLines = 3
        name.lineBreakMode = .byCharWrapping
        countLabel.font = .systemFont(ofSize: 12, weight: .medium)
        countLabel.textColor = .trackerText
        button.tintColor = .white
        button.setPreferredSymbolConfiguration(.init(pointSize: 14, weight: .semibold), forImageIn: .normal)
        button.addTarget(self, action: #selector(toggle), for: .touchUpInside)
        circle.layer.cornerRadius = 17

        for item in [card, countLabel, circle, button] {
            item.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(item)
        }
        for item in [emoji, name] {
            item.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(item)
        }
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            card.heightAnchor.constraint(equalToConstant: 90),
            emoji.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            emoji.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            emoji.widthAnchor.constraint(equalToConstant: 24),
            emoji.heightAnchor.constraint(equalTo: emoji.widthAnchor),
            name.leadingAnchor.constraint(equalTo: emoji.leadingAnchor),
            name.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            name.topAnchor.constraint(greaterThanOrEqualTo: emoji.bottomAnchor, constant: 2),
            name.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            countLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            countLabel.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            countLabel.trailingAnchor.constraint(lessThanOrEqualTo: button.leadingAnchor),
            button.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 3),
            button.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -7),
            button.widthAnchor.constraint(equalToConstant: 44),
            button.heightAnchor.constraint(equalTo: button.widthAnchor),
            circle.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            circle.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            circle.widthAnchor.constraint(equalToConstant: 34),
            circle.heightAnchor.constraint(equalTo: circle.widthAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func configure(tracker: Tracker, count: Int, completed: Bool, canComplete: Bool) {
        card.backgroundColor = tracker.color
        emoji.text = tracker.emoji
        name.text = tracker.name
        countLabel.text = Self.dayCountText(count)
        circle.backgroundColor = tracker.color.withAlphaComponent(completed ? 0.3 : 1)
        circle.alpha = canComplete ? 1 : 0.5
        button.isEnabled = canComplete
        button.setImage(UIImage(systemName: completed ? "checkmark" : "plus"), for: .normal)
        button.accessibilityLabel = completed ? "Снять отметку" : "Отметить выполнение"
        button.accessibilityValue = tracker.name
    }

    @objc private func toggle() {
        onToggle?()
    }

    static func dayCountText(_ count: Int) -> String {
        let word: String
        switch (count % 100, count % 10) {
        case (11...14, _): word = "дней"
        case (_, 1): word = "день"
        case (_, 2...4): word = "дня"
        default: word = "дней"
        }
        return "\(count) \(word)"
    }
}

final class CategoryHeader: UICollectionReusableView {
    static let identifier = "CategoryHeader"
    let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 19, weight: .bold)
        titleLabel.textColor = .trackerText
        titleLabel.accessibilityTraits = .header
        addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 28),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -28),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }
}
