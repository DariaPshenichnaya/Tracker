import UIKit

final class CategoriesViewController: UIViewController {
    private let viewModel: CategoriesViewModel
    private var rows: [CategoriesViewModel.Row] = []
    private let categoriesTableView = UITableView()
    private let emptyStackView = UIStackView()

    init(viewModel: CategoriesViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        let titleLabel = UILabel.formHeading("Категория")
        let addButton = UIButton.primary(title: "Добавить категорию")
        addButton.addTarget(self, action: #selector(addCategory), for: .touchUpInside)

        categoriesTableView.dataSource = self
        categoriesTableView.delegate = self
        categoriesTableView.backgroundColor = .clear
        categoriesTableView.separatorStyle = .none
        categoriesTableView.rowHeight = 75
        categoriesTableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.identifier)

        let emptyLabel = UILabel()
        emptyLabel.text = "Привычки и события можно\nобъединить по смыслу"
        emptyLabel.textColor = .trackerText
        emptyLabel.font = .systemFont(ofSize: 12, weight: .medium)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyStackView.axis = .vertical
        emptyStackView.alignment = .center
        emptyStackView.spacing = 8
        emptyStackView.addArrangedSubview(UIImageView(image: UIImage(resource: .emptyList)))
        emptyStackView.addArrangedSubview(emptyLabel)

        for item in [titleLabel, categoriesTableView, emptyStackView, addButton] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 26),
            titleLabel.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            categoriesTableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            categoriesTableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            categoriesTableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            categoriesTableView.bottomAnchor.constraint(equalTo: addButton.topAnchor, constant: -16),
            emptyStackView.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            emptyStackView.centerYAnchor.constraint(equalTo: categoriesTableView.centerYAnchor),
            addButton.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -16)
        ])

        viewModel.onRowsChange = { [weak self] rows in
            self?.rows = rows
            self?.emptyStackView.isHidden = !rows.isEmpty
            self?.categoriesTableView.reloadData()
        }
        do {
            try viewModel.load()
        } catch {
            emptyLabel.text = "Не удалось загрузить категории"
            addButton.isEnabled = false
        }
    }

    @objc private func addCategory() {
        showCategoryForm(title: nil)
    }

    private func showCategoryForm(title: String?) {
        let formViewModel = CategoryFormViewModel(categories: viewModel, originalTitle: title)
        let categoryFormViewController = CategoryFormViewController(viewModel: formViewModel)
        present(categoryFormViewController, animated: true)
    }

    private func confirmDeletion(_ title: String, at indexPath: IndexPath) {
        let alert = UIAlertController(
            title: "Удалить категорию и все её трекеры?",
            message: nil,
            preferredStyle: .actionSheet
        )
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive) { [weak self] _ in
            do {
                try self?.viewModel.delete(title)
            } catch {
                self?.showStorageError("Не удалось удалить категорию")
            }
        })
        alert.addAction(UIAlertAction(title: "Отменить", style: .cancel))
        alert.popoverPresentationController?.sourceView = categoriesTableView
        alert.popoverPresentationController?.sourceRect = categoriesTableView.rectForRow(at: indexPath)
        present(alert, animated: true)
    }
}

extension CategoriesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.identifier, for: indexPath
        ) as? CategoryCell else {
            assertionFailure("Ожидалась CategoryCell. Проверьте регистрацию ячейки категории.")
            return UITableViewCell()
        }
        cell.configure(rows[indexPath.row], first: indexPath.row == 0, last: indexPath.row == rows.count - 1)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard viewModel.select(at: indexPath.row) else { return }
        dismiss(animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        contextMenuConfigurationForRowAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        guard rows.indices.contains(indexPath.row) else { return nil }
        let title = rows[indexPath.row].title
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let edit = UIAction(title: "Редактировать") { [weak self] _ in
                self?.showCategoryForm(title: title)
            }
            let delete = UIAction(title: "Удалить", attributes: .destructive) { [weak self] _ in
                self?.confirmDeletion(title, at: indexPath)
            }
            return UIMenu(children: [edit, delete])
        }
    }
}

private final class CategoryCell: UITableViewCell {
    static let identifier = "CategoryCell"
    private let separatorView = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .trackerField
        tintColor = .trackerBlue
        layer.cornerRadius = 16
        clipsToBounds = true
        separatorView.backgroundColor = .trackerGray
        separatorView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(separatorView)
        NSLayoutConstraint.activate([
            separatorView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            separatorView.bottomAnchor.constraint(equalTo: bottomAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func configure(_ row: CategoriesViewModel.Row, first: Bool, last: Bool) {
        var content = defaultContentConfiguration()
        content.text = row.title
        content.textProperties.color = .trackerText
        content.textProperties.font = .systemFont(ofSize: 17)
        contentConfiguration = content
        accessoryType = row.isSelected ? .checkmark : .none
        separatorView.isHidden = last
        var corners: CACornerMask = []
        if first { corners.formUnion([.layerMinXMinYCorner, .layerMaxXMinYCorner]) }
        if last { corners.formUnion([.layerMinXMaxYCorner, .layerMaxXMaxYCorner]) }
        layer.maskedCorners = corners
    }
}
