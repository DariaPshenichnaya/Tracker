import UIKit

final class HabitStylePicker: UIStackView {

    private enum Grid {
        static let cellSize: CGFloat = 52
        static let columns: CGFloat = 6
        static let inset: CGFloat = 2
    }

    private static let emojis = [
        "🙂", "😻", "🌺", "🐶", "❤️", "😱",
        "😇", "😡", "🥶", "🤔", "🙌", "🍔",
        "🥦", "🏓", "🥇", "🎸", "🏝️", "😪"
    ]
    private static let colors: [(name: String, rgb: Int32)] = [
        ("Красный", 0xFD4C49), ("Оранжевый", 0xFF881E), ("Синий", 0x007BFA),
        ("Фиолетовый", 0x6E44FE), ("Зелёный", 0x33CF69), ("Розовый", 0xE66DD4),
        ("Светло-розовый", 0xF9D4D4), ("Голубой", 0x34A7FE), ("Мятный", 0x46E69D),
        ("Тёмно-синий", 0x35347C), ("Коралловый", 0xFF674D), ("Малиновый", 0xFF99CC),
        ("Персиковый", 0xF6C48B), ("Васильковый", 0x7994F5), ("Пурпурный", 0x832CF1),
        ("Сиреневый", 0xAD56DA), ("Лавандовый", 0x8D72E6), ("Травяной", 0x2FD058)
    ]

    private let emojiCollectionView = makeGrid()
    private let colorCollectionView = makeGrid()
    var onSelectionChange: (() -> Void)?

    var emoji: String? {
        emojiCollectionView.indexPathsForSelectedItems?.first.map { Self.emojis[$0.item] }
    }

    var color: UIColor? {
        colorCollectionView.indexPathsForSelectedItems?.first.map { UIColor(rgb: Self.colors[$0.item].rgb) }
    }

    func selectStyle(of tracker: Tracker) {
        if let index = Self.emojis.firstIndex(of: tracker.emoji) {
            emojiCollectionView.selectItem(at: IndexPath(item: index, section: 0), animated: false, scrollPosition: [])
        }
        if let index = Self.colors.firstIndex(where: { $0.rgb == tracker.color.rgb }) {
            colorCollectionView.selectItem(at: IndexPath(item: index, section: 0), animated: false, scrollPosition: [])
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        axis = .vertical
        spacing = 24
        addSection(title: "Emoji", grid: emojiCollectionView)
        addSection(title: "Цвет", grid: colorCollectionView)
        setCustomSpacing(36, after: emojiCollectionView)
    }

    @available(*, unavailable)
    required init(coder: NSCoder) { fatalError() }

    private static func makeGrid() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: Grid.cellSize, height: Grid.cellSize)
        layout.minimumLineSpacing = 0
        layout.sectionInset = UIEdgeInsets(top: 0, left: Grid.inset, bottom: 0, right: Grid.inset)
        return UICollectionView(frame: .zero, collectionViewLayout: layout)
    }

    private func addSection(title: String, grid: UICollectionView) {
        let heading = UILabel()
        heading.text = title
        heading.textColor = .trackerText
        heading.font = .systemFont(ofSize: 19, weight: .bold)
        heading.accessibilityTraits = .header
        let header = UIView()
        heading.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(heading)
        NSLayoutConstraint.activate([
            heading.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 12),
            heading.topAnchor.constraint(equalTo: header.topAnchor),
            heading.bottomAnchor.constraint(equalTo: header.bottomAnchor)
        ])
        addArrangedSubview(header)

        grid.backgroundColor = .clear
        grid.isScrollEnabled = false
        grid.dataSource = self
        grid.delegate = self
        grid.register(StyleCell.self, forCellWithReuseIdentifier: StyleCell.reuseIdentifier)
        grid.heightAnchor.constraint(equalToConstant: 3 * Grid.cellSize).isActive = true
        addArrangedSubview(grid)
    }
}

extension HabitStylePicker: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView === emojiCollectionView ? Self.emojis.count : Self.colors.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: StyleCell.reuseIdentifier, for: indexPath
        ) as? StyleCell else {
            assertionFailure("Ожидалась StyleCell. Проверьте регистрацию ячейки выбора оформления.")
            return UICollectionViewCell()
        }

        if collectionView === emojiCollectionView {
            cell.configure(emoji: Self.emojis[indexPath.item])
        } else {
            let color = Self.colors[indexPath.item]
            cell.configure(color: UIColor(rgb: color.rgb), name: color.name)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onSelectionChange?()
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        let availableWidth = collectionView.bounds.width - 2 * Grid.inset - Grid.columns * Grid.cellSize
        return max(0, floor(availableWidth / (Grid.columns - 1)))
    }
}

private final class StyleCell: UICollectionViewCell {

    static let reuseIdentifier = "StyleCell"
    private let sampleLabel = UILabel()
    private let selectionView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isAccessibilityElement = true
        selectedBackgroundView = selectionView
        sampleLabel.font = .systemFont(ofSize: 32)
        sampleLabel.textAlignment = .center
        sampleLabel.layer.cornerRadius = 8
        sampleLabel.clipsToBounds = true
        sampleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(sampleLabel)
        NSLayoutConstraint.activate([
            sampleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            sampleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            sampleLabel.widthAnchor.constraint(equalToConstant: 40),
            sampleLabel.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func configure(emoji: String) {
        sampleLabel.text = emoji
        selectionView.backgroundColor = UIColor(rgb: 0xE6E8EB)
        selectionView.layer.cornerRadius = 16
        accessibilityLabel = emoji
    }

    func configure(color: UIColor, name: String) {
        sampleLabel.backgroundColor = color
        selectionView.layer.borderWidth = 3
        selectionView.layer.borderColor = color.withAlphaComponent(0.3).cgColor
        selectionView.layer.cornerRadius = 12
        accessibilityLabel = name
    }
}
