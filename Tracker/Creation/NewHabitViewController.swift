import UIKit

final class NewHabitViewController: UIViewController {
    var onCreate: ((String, Set<WeekDay>) -> Void)?

    private let content = UIStackView()
    private let nameField = UITextField()
    private let errorLabel = UILabel()
    private let scheduleButton = UIButton(type: .custom)
    private let createButton = UIButton.primary(title: "Создать")
    private var schedule: Set<WeekDay> = []
    private let maxNameLength = 38

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        let heading = UILabel.formHeading("Новая привычка")
        let scroll = UIScrollView()
        scroll.keyboardDismissMode = .interactive
        let tap = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tap.cancelsTouchesInView = false
        scroll.addGestureRecognizer(tap)

        configureNameField()
        content.addArrangedSubview(nameField)
        content.addArrangedSubview(errorLabel)
        content.addArrangedSubview(makeSettings())
        content.axis = .vertical
        content.spacing = 24
        let actions = makeActions()

        for item in [heading, scroll, actions] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            heading.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 26),
            heading.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scroll.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: actions.topAnchor, constant: -12),
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 26),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -16),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -8),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -32),
            actions.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            actions.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            actions.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -16)
        ])
        validateForm()
    }

    private func configureNameField() {
        nameField.placeholder = "Введите название трекера"
        nameField.accessibilityIdentifier = "habitName"
        nameField.textColor = .trackerText
        nameField.backgroundColor = .trackerField
        nameField.font = .systemFont(ofSize: 17)
        nameField.layer.cornerRadius = 16
        nameField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        nameField.leftViewMode = .always
        nameField.clearButtonMode = .whileEditing
        nameField.returnKeyType = .done
        nameField.heightAnchor.constraint(equalToConstant: 75).isActive = true
        nameField.addTarget(self, action: #selector(validateForm), for: .editingChanged)
        nameField.addTarget(self, action: #selector(hideKeyboard), for: .editingDidEndOnExit)

        errorLabel.text = "Ограничение \(maxNameLength) символов"
        errorLabel.textAlignment = .center
        errorLabel.font = .systemFont(ofSize: 17)
        errorLabel.textColor = .trackerRed
    }

    private func makeSettings() -> UIView {
        let category = UIButton(type: .custom)
        category.isEnabled = false
        for (button, title) in [(category, "Категория"), (scheduleButton, "Расписание")] {
            button.setTitle(title, for: .normal)
            button.setTitleColor(.trackerText, for: .normal)
            button.setTitleColor(.trackerText, for: .disabled)
            button.titleLabel?.font = .systemFont(ofSize: 17)
            button.contentHorizontalAlignment = .leading
            button.heightAnchor.constraint(equalToConstant: 75).isActive = true
            let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
            arrow.tintColor = .trackerGray
            arrow.translatesAutoresizingMaskIntoConstraints = false
            button.addSubview(arrow)
            NSLayoutConstraint.activate([
                arrow.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -6),
                arrow.centerYAnchor.constraint(equalTo: button.centerYAnchor)
            ])
        }
        scheduleButton.accessibilityIdentifier = "schedule"
        scheduleButton.titleLabel?.numberOfLines = 2
        scheduleButton.addTarget(self, action: #selector(showSchedule), for: .touchUpInside)
        let separator = UIView()
        separator.backgroundColor = .trackerGray
        separator.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
        let group = UIStackView(arrangedSubviews: [category, separator, scheduleButton])
        group.axis = .vertical
        group.isLayoutMarginsRelativeArrangement = true
        group.directionalLayoutMargins = .init(top: 0, leading: 16, bottom: 0, trailing: 16)
        group.backgroundColor = .trackerField
        group.layer.cornerRadius = 16
        return group
    }

    private func makeActions() -> UIStackView {
        let cancel = UIButton.primary(title: "Отменить")
        cancel.backgroundColor = .clear
        cancel.layer.borderWidth = 1
        cancel.layer.borderColor = UIColor.trackerRed.cgColor
        cancel.setTitleColor(.trackerRed, for: .normal)
        cancel.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [cancel, createButton])
        actions.distribution = .fillEqually
        actions.spacing = 8
        return actions
    }

    @objc private func showSchedule() {
        hideKeyboard()
        let editor = ScheduleViewController(selectedDays: schedule)
        editor.onDone = { [weak self] days in
            self?.schedule = days
            self?.updateScheduleTitle()
            self?.validateForm()
        }
        present(editor, animated: true)
    }

    private func updateScheduleTitle() {
        let title = NSMutableAttributedString(string: "Расписание", attributes: [
            .foregroundColor: UIColor.trackerText, .font: UIFont.systemFont(ofSize: 17)
        ])
        if !schedule.isEmpty {
            title.append(NSAttributedString(string: "\n" + WeekDay.summary(for: schedule), attributes: [
                .foregroundColor: UIColor.trackerGray, .font: UIFont.systemFont(ofSize: 17)
            ]))
        }
        scheduleButton.setAttributedTitle(title, for: .normal)
    }

    private var name: String {
        nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    @objc private func validateForm() {
        let tooLong = (nameField.text?.count ?? 0) > maxNameLength
        errorLabel.isHidden = !tooLong
        content.setCustomSpacing(tooLong ? 8 : 24, after: nameField)
        createButton.isEnabled = !tooLong && !name.isEmpty && !schedule.isEmpty
        createButton.backgroundColor = createButton.isEnabled ? .trackerText : .trackerGray
    }

    @objc private func hideKeyboard() {
        nameField.resignFirstResponder()
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func createTapped() {
        guard createButton.isEnabled else { return }
        onCreate?(name, schedule)
        dismiss(animated: true)
    }
}
