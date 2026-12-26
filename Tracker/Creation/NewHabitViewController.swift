//
//  NewHabitViewController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class NewHabitViewController: UIViewController {

    // MARK: - Constants

    private enum Constants {
        static let maxNameLength = 38
        static let horizontalInset: CGFloat = 16
        static let buttonHorizontalInset: CGFloat = 20
        static let topInset: CGFloat = 26
        static let scrollViewSpacing: CGFloat = 12
        static let contentBottomInset: CGFloat = 8
        static let buttonBottomInset: CGFloat = 16
        static let cornerRadius: CGFloat = 16
        static let fieldHeight: CGFloat = 75
        static let fontSize: CGFloat = 17
        static let contentSpacing: CGFloat = 24
        static let errorSpacing: CGFloat = 8
        static let buttonSpacing: CGFloat = 8
        static let separatorHeight: CGFloat = 0.5
        static let chevronInset: CGFloat = 6
    }

    // MARK: - Properties

    var onCreate: ((Tracker, String) throws -> Void)?
    private let categoriesViewModel: CategoriesViewModel

    private var schedule: Set<Weekday> = []
    private var trimmedName: String {
        nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    // MARK: - UI Elements

    private let titleLabel = UILabel.formHeading("Создание привычки")
    private let stylePicker = HabitStylePicker(frame: .zero)

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .interactive
        return scrollView
    }()

    private let contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = Constants.contentSpacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private let nameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.accessibilityIdentifier = "habitName"
        textField.textColor = .trackerText
        textField.backgroundColor = .trackerField
        textField.font = .systemFont(ofSize: Constants.fontSize)
        textField.layer.cornerRadius = Constants.cornerRadius
        textField.leftView = UIView(
            frame: CGRect(x: 0, y: 0, width: Constants.horizontalInset, height: 1)
        )
        textField.leftViewMode = .always
        textField.clearButtonMode = .whileEditing
        textField.returnKeyType = .done
        return textField
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "Ограничение \(Constants.maxNameLength) символов"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: Constants.fontSize)
        label.textColor = .trackerRed
        label.isHidden = true
        return label
    }()

    private let categoryButton: UIButton = {
        let button = NewHabitViewController.makeSettingsButton(title: "Категория")
        button.accessibilityIdentifier = "category"
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.lineBreakMode = .byTruncatingTail
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.75
        return button
    }()

    private let scheduleButton: UIButton = {
        let button = NewHabitViewController.makeSettingsButton(title: "Расписание")
        button.accessibilityIdentifier = "schedule"
        button.titleLabel?.numberOfLines = 2
        return button
    }()

    private let cancelButton: UIButton = {
        let button = UIButton.primary(title: "Отменить")
        button.backgroundColor = .clear
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.trackerRed.cgColor
        button.setTitleColor(.trackerRed, for: .normal)
        return button
    }()

    private let createButton = UIButton.primary(title: "Создать")
    private lazy var actionsStackView = makeActionsStackView()

    // MARK: - Lifecycle

    init(categoryStore: TrackerCategoryStore) {
        categoriesViewModel = CategoriesViewModel(store: categoryStore)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupConstraints()
        setupActions()
        setupGestureRecognizers()
        validateForm()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = .trackerBackground
        for subview in [titleLabel, scrollView, actionsStackView] {
            subview.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(subview)
        }

        scrollView.addSubview(contentStackView)
        contentStackView.addArrangedSubview(nameTextField)
        contentStackView.addArrangedSubview(errorLabel)
        let settings = makeSettingsStackView()
        contentStackView.addArrangedSubview(settings)
        contentStackView.setCustomSpacing(32, after: settings)
        contentStackView.addArrangedSubview(stylePicker)
    }

    private func setupConstraints() {
        let safeArea = view.safeAreaLayoutGuide
        let contentGuide = scrollView.contentLayoutGuide

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: Constants.topInset),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.scrollViewSpacing),
            scrollView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            scrollView.bottomAnchor.constraint(
                equalTo: actionsStackView.topAnchor,
                constant: -Constants.scrollViewSpacing
            ),

            contentStackView.topAnchor.constraint(equalTo: contentGuide.topAnchor, constant: Constants.topInset),
            contentStackView.leadingAnchor.constraint(
                equalTo: contentGuide.leadingAnchor,
                constant: Constants.horizontalInset
            ),
            contentStackView.trailingAnchor.constraint(
                equalTo: contentGuide.trailingAnchor,
                constant: -Constants.horizontalInset
            ),
            contentStackView.bottomAnchor.constraint(
                equalTo: contentGuide.bottomAnchor,
                constant: -Constants.contentBottomInset
            ),
            contentStackView.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor,
                constant: -2 * Constants.horizontalInset
            ),

            nameTextField.heightAnchor.constraint(equalToConstant: Constants.fieldHeight),

            actionsStackView.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: Constants.buttonHorizontalInset
            ),
            actionsStackView.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -Constants.buttonHorizontalInset
            ),
            actionsStackView.bottomAnchor.constraint(
                equalTo: view.keyboardLayoutGuide.topAnchor,
                constant: -Constants.buttonBottomInset
            )
        ])
    }

    private func setupActions() {
        categoryButton.addTarget(self, action: #selector(showCategories), for: .touchUpInside)
        categoriesViewModel.onSelectionChange = { [weak self] title in
            guard let self else { return }
            self.updateTitle("Категория", subtitle: title, for: self.categoryButton)
            self.validateForm()
        }
        stylePicker.onSelectionChange = { [weak self] in self?.validateForm() }
        nameTextField.addTarget(self, action: #selector(validateForm), for: .editingChanged)
        nameTextField.addTarget(self, action: #selector(hideKeyboard), for: .editingDidEndOnExit)
        scheduleButton.addTarget(self, action: #selector(showSchedule), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)
    }

    private func setupGestureRecognizers() {
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tapGestureRecognizer.cancelsTouchesInView = false
        scrollView.addGestureRecognizer(tapGestureRecognizer)
    }

    // MARK: - UI Factories

    private static func makeSettingsButton(title: String) -> UIButton {
        let button = SettingsButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.trackerText, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: Constants.fontSize)
        button.contentHorizontalAlignment = .leading

        let chevronImageView = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevronImageView.tintColor = .trackerGray
        chevronImageView.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(chevronImageView)

        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: Constants.fieldHeight),

            chevronImageView.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -Constants.chevronInset),
            chevronImageView.centerYAnchor.constraint(equalTo: button.centerYAnchor)
        ])
        return button
    }

    private func makeSettingsStackView() -> UIStackView {
        let separator = UIView()
        separator.backgroundColor = .trackerGray
        separator.heightAnchor.constraint(equalToConstant: Constants.separatorHeight).isActive = true

        let settingsStackView = UIStackView(arrangedSubviews: [categoryButton, separator, scheduleButton])
        settingsStackView.axis = .vertical
        settingsStackView.isLayoutMarginsRelativeArrangement = true
        settingsStackView.directionalLayoutMargins = .init(
            top: 0,
            leading: Constants.horizontalInset,
            bottom: 0,
            trailing: Constants.horizontalInset
        )
        settingsStackView.backgroundColor = .trackerField
        settingsStackView.layer.cornerRadius = Constants.cornerRadius
        return settingsStackView
    }

    private func makeActionsStackView() -> UIStackView {
        let actionsStackView = UIStackView(arrangedSubviews: [cancelButton, createButton])
        actionsStackView.distribution = .fillEqually
        actionsStackView.spacing = Constants.buttonSpacing
        return actionsStackView
    }

    // MARK: - Form

    private func updateTitle(_ heading: String, subtitle: String?, for button: UIButton) {
        let font = UIFont.systemFont(ofSize: Constants.fontSize)
        let title = NSMutableAttributedString(
            string: heading,
            attributes: [.foregroundColor: UIColor.trackerText, .font: font]
        )
        if let subtitle {
            let detail = NSAttributedString(
                string: "\n" + subtitle,
                attributes: [.foregroundColor: UIColor.trackerGray, .font: font]
            )
            title.append(detail)
        }
        button.setAttributedTitle(title, for: .normal)
    }

    @objc private func validateForm() {
        let isNameTooLong = (nameTextField.text?.count ?? 0) > Constants.maxNameLength
        errorLabel.isHidden = !isNameTooLong
        contentStackView.setCustomSpacing(
            isNameTooLong ? Constants.errorSpacing : Constants.contentSpacing,
            after: nameTextField
        )

        createButton.isEnabled = !isNameTooLong && !trimmedName.isEmpty && !schedule.isEmpty
            && categoriesViewModel.selectedTitle != nil && stylePicker.emoji != nil && stylePicker.color != nil
        createButton.backgroundColor = createButton.isEnabled ? .trackerText : .trackerGray
    }

    // MARK: - Actions

    @objc private func showCategories() {
        hideKeyboard()
        present(CategoriesViewController(viewModel: categoriesViewModel), animated: true)
    }

    @objc private func showSchedule() {
        hideKeyboard()

        let scheduleViewController = ScheduleViewController(selectedDays: schedule)
        scheduleViewController.onDone = { [weak self] days in
            guard let self else { return }
            self.schedule = days
            let subtitle = days.isEmpty ? nil : Weekday.summary(for: days)
            self.updateTitle("Расписание", subtitle: subtitle, for: self.scheduleButton)
            self.validateForm()
        }
        present(scheduleViewController, animated: true)
    }

    @objc private func hideKeyboard() {
        nameTextField.resignFirstResponder()
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func createTapped() {
        guard createButton.isEnabled, let emoji = stylePicker.emoji, let color = stylePicker.color,
              let categoryTitle = categoriesViewModel.selectedTitle, let onCreate else { return }
        let tracker = Tracker(id: UUID(), name: trimmedName, color: color, emoji: emoji, schedule: schedule)
        do {
            try onCreate(tracker, categoryTitle)
            dismiss(animated: true)
        } catch {
            showStorageError("Не удалось сохранить привычку")
        }
    }
}

private final class SettingsButton: UIButton {
    override func layoutSubviews() {
        super.layoutSubviews()
        guard let titleLabel else { return }
        // Оставляем место для стрелки справа от подзаголовка.
        titleLabel.frame.size.width = max(0, bounds.width - 28)
    }
}
