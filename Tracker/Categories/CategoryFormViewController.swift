import UIKit

final class CategoryFormViewController: UIViewController {
    private let viewModel: CategoriesViewModel
    private let originalTitle: String?
    private let categoryTextField = UITextField()
    private let doneButton = UIButton.primary(title: "Готово")

    init(viewModel: CategoriesViewModel, title: String?) {
        self.viewModel = viewModel
        originalTitle = title
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        let titleLabel = UILabel.formHeading(originalTitle == nil ? "Новая категория" : "Редактирование категории")
        categoryTextField.text = originalTitle
        categoryTextField.placeholder = "Введите название категории"
        categoryTextField.accessibilityIdentifier = "categoryName"
        categoryTextField.textColor = .trackerText
        categoryTextField.font = .systemFont(ofSize: 17)
        categoryTextField.backgroundColor = .trackerField
        categoryTextField.layer.cornerRadius = 16
        categoryTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        categoryTextField.leftViewMode = .always
        categoryTextField.clearButtonMode = .whileEditing
        categoryTextField.returnKeyType = .done
        categoryTextField.addTarget(self, action: #selector(validateCategoryName), for: .editingChanged)
        categoryTextField.addTarget(self, action: #selector(save), for: .editingDidEndOnExit)
        doneButton.accessibilityIdentifier = "saveCategory"
        doneButton.addTarget(self, action: #selector(save), for: .touchUpInside)
        validateCategoryName()

        for item in [titleLabel, categoryTextField, doneButton] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 26),
            titleLabel.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            categoryTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            categoryTextField.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            categoryTextField.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            categoryTextField.heightAnchor.constraint(equalToConstant: 75),
            doneButton.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -16)
        ])
    }

    @objc private func validateCategoryName() {
        doneButton.isEnabled = viewModel.canSave(categoryTextField.text ?? "", replacing: originalTitle)
        doneButton.backgroundColor = doneButton.isEnabled ? .trackerText : .trackerGray
    }

    @objc private func save() {
        guard doneButton.isEnabled, let title = categoryTextField.text else { return }
        do {
            try viewModel.save(title, replacing: originalTitle)
            dismiss(animated: true)
        } catch {
            showStorageError("Не удалось сохранить категорию")
        }
    }
}
