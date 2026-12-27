//
//  TrackerCell.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class TrackerCell: UICollectionViewCell {

    // MARK: - Properties

    static let reuseIdentifier = "TrackerCell"
    var onCompletionToggle: (() -> Void)?

    // MARK: - UI Elements

    private let cardView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let pinImageView = UIImageView(image: UIImage(systemName: "pin.fill"))

    private let emojiLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textAlignment = .center
        label.backgroundColor = .white.withAlphaComponent(0.3)
        label.layer.cornerRadius = 12
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .white
        label.numberOfLines = 3
        label.lineBreakMode = .byCharWrapping
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let daysCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .trackerText
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let completionButton: UIButton = {
        let button = UIButton(type: .custom)
        button.tintColor = .trackerBackground
        button.setPreferredSymbolConfiguration(
            .init(pointSize: 14, weight: .semibold),
            forImageIn: .normal
        )
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let completionBackgroundView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 17
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)

        setupUI()
        setupConstraints()
        setupActions()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configuration

    func configure(tracker: Tracker, count: Int, isCompleted: Bool, canComplete: Bool) {
        cardView.backgroundColor = tracker.color
        emojiLabel.text = tracker.emoji
        nameLabel.text = tracker.name
        pinImageView.isHidden = !tracker.isPinned
        daysCountLabel.text = Self.dayCountText(count)

        completionBackgroundView.backgroundColor = tracker.color.withAlphaComponent(isCompleted ? 0.3 : 1)
        completionBackgroundView.alpha = canComplete ? 1 : 0.5
        completionButton.isEnabled = canComplete
        completionButton.setImage(UIImage(systemName: isCompleted ? "checkmark" : "plus"), for: .normal)
        completionButton.accessibilityLabel = isCompleted ? String(localized: "trackers.undo") : String(localized: "trackers.complete")
        completionButton.accessibilityValue = tracker.name
    }

    static func dayCountText(_ count: Int) -> String {
        String.localizedStringWithFormat(NSLocalizedString("tracker.days", comment: "Completed days"), count)
    }

    // MARK: - Setup

    private func setupUI() {
        contentView.addSubview(cardView)
        pinImageView.translatesAutoresizingMaskIntoConstraints = false
        pinImageView.tintColor = .white
        pinImageView.contentMode = .scaleAspectFit
        cardView.addSubview(pinImageView)
        cardView.addSubview(emojiLabel)
        cardView.addSubview(nameLabel)

        contentView.addSubview(daysCountLabel)
        contentView.addSubview(completionBackgroundView)
        contentView.addSubview(completionButton)
    }

    private func setupConstraints() {
        setupCardConstraints()
        setupCompletionConstraints()
    }

    private func setupCardConstraints() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.heightAnchor.constraint(equalToConstant: 90),

            emojiLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            emojiLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            emojiLabel.widthAnchor.constraint(equalToConstant: 24),
            emojiLabel.heightAnchor.constraint(equalTo: emojiLabel.widthAnchor),

            pinImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            pinImageView.centerYAnchor.constraint(equalTo: emojiLabel.centerYAnchor),
            pinImageView.widthAnchor.constraint(equalToConstant: 12),
            pinImageView.heightAnchor.constraint(equalToConstant: 12),

            nameLabel.leadingAnchor.constraint(equalTo: emojiLabel.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            nameLabel.topAnchor.constraint(greaterThanOrEqualTo: emojiLabel.bottomAnchor, constant: 2),
            nameLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12)
        ])
    }

    private func setupCompletionConstraints() {
        NSLayoutConstraint.activate([
            daysCountLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            daysCountLabel.centerYAnchor.constraint(equalTo: completionButton.centerYAnchor),
            daysCountLabel.trailingAnchor.constraint(lessThanOrEqualTo: completionButton.leadingAnchor),

            completionButton.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 3),
            completionButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -7),
            completionButton.widthAnchor.constraint(equalToConstant: 44),
            completionButton.heightAnchor.constraint(equalTo: completionButton.widthAnchor),

            completionBackgroundView.centerXAnchor.constraint(equalTo: completionButton.centerXAnchor),
            completionBackgroundView.centerYAnchor.constraint(equalTo: completionButton.centerYAnchor),
            completionBackgroundView.widthAnchor.constraint(equalToConstant: 34),
            completionBackgroundView.heightAnchor.constraint(equalTo: completionBackgroundView.widthAnchor)
        ])
    }

    private func setupActions() {
        completionButton.addTarget(self, action: #selector(didTapCompletionButton), for: .touchUpInside)
    }

    // MARK: - Actions

    @objc private func didTapCompletionButton() {
        onCompletionToggle?()
    }
}
