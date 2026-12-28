import UIKit

struct StatisticsViewModel {
    let title = String(localized: "tabBar.statistics")
    private let recordStore: TrackerRecordStore

    init(recordStore: TrackerRecordStore = TrackerDatabase.shared.recordStore) {
        self.recordStore = recordStore
    }

    var completedCount: Int { recordStore.completedCount }
}

final class StatisticsViewController: UIViewController {
    private let viewModel: StatisticsViewModel
    private let headingLabel = UILabel()
    private lazy var countLabel = UILabel()
    private lazy var emptyStackView = makeEmptyStackView()
    private lazy var statisticCard = makeStatisticCard()
    private weak var borderGradient: CAGradientLayer?
    private var displayedView: UIView?

    init(viewModel: StatisticsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = viewModel.title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        headingLabel.text = viewModel.title
        headingLabel.textColor = .trackerText
        headingLabel.font = .systemFont(ofSize: 34, weight: .bold)
        headingLabel.accessibilityTraits = .header
        headingLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headingLabel)

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            headingLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 44),
            headingLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let count = viewModel.completedCount
        if count > 0 { countLabel.text = String(count) }
        displayedView?.isHidden = true
        displayedView = count == 0 ? emptyStackView : statisticCard
        displayedView?.isHidden = false
    }

    private func makeEmptyStackView() -> UIStackView {
        let emptyStackView = UIStackView()
        let emojiImageView = UIImageView(image: emptyStatisticsImage())
        let messageLabel = UILabel()
        messageLabel.text = String(localized: "statistics.empty")
        messageLabel.font = .systemFont(ofSize: 12, weight: .medium)
        messageLabel.textColor = .trackerText
        emptyStackView.axis = .vertical
        emptyStackView.alignment = .center
        emptyStackView.spacing = 8
        emptyStackView.addArrangedSubview(emojiImageView)
        emptyStackView.addArrangedSubview(messageLabel)
        emptyStackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStackView)
        NSLayoutConstraint.activate([
            emptyStackView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 20)
        ])
        return emptyStackView
    }

    private func emptyStatisticsImage() -> UIImage {
        let size = CGSize(width: 80, height: 80)
        let image = UIGraphicsImageRenderer(size: size).image { _ in
            let emoji = NSAttributedString(string: "🥲", attributes: [.font: UIFont.systemFont(ofSize: 70)])
            let textSize = emoji.size()
            emoji.draw(at: CGPoint(x: (size.width - textSize.width) / 2, y: (size.height - textSize.height) / 2))
        }
        guard let input = CIImage(image: image) else { return image }
        let grayscale = input.applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 0])
        return UIImage(ciImage: grayscale, scale: image.scale, orientation: .up)
    }

    private func makeStatisticCard() -> UIView {
        let statisticCard = UIView()
        let borderGradient = CAGradientLayer()
        borderGradient.colors = [UIColor.trackerRed.cgColor, UIColor(rgb: 0x46E69D).cgColor, UIColor.trackerBlue.cgColor]
        borderGradient.startPoint = CGPoint(x: 0, y: 0.5)
        borderGradient.endPoint = CGPoint(x: 1, y: 0.5)
        borderGradient.cornerRadius = 16
        statisticCard.layer.addSublayer(borderGradient)
        self.borderGradient = borderGradient
        countLabel.font = .systemFont(ofSize: 34, weight: .bold)
        countLabel.textColor = .trackerText
        countLabel.accessibilityIdentifier = "completedCount"
        let captionLabel = UILabel()
        captionLabel.text = String(localized: "statistics.completed")
        captionLabel.textColor = .trackerText
        captionLabel.font = .systemFont(ofSize: 12, weight: .medium)
        let labelsStackView = UIStackView(arrangedSubviews: [countLabel, captionLabel])
        labelsStackView.axis = .vertical
        labelsStackView.spacing = 7
        labelsStackView.backgroundColor = .trackerBackground
        labelsStackView.layer.cornerRadius = 15
        labelsStackView.isLayoutMarginsRelativeArrangement = true
        labelsStackView.directionalLayoutMargins = .init(top: 11, leading: 11, bottom: 11, trailing: 11)
        labelsStackView.translatesAutoresizingMaskIntoConstraints = false
        statisticCard.addSubview(labelsStackView)
        statisticCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statisticCard)
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            statisticCard.topAnchor.constraint(equalTo: headingLabel.bottomAnchor, constant: 40),
            statisticCard.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            statisticCard.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            labelsStackView.topAnchor.constraint(equalTo: statisticCard.topAnchor, constant: 1),
            labelsStackView.leadingAnchor.constraint(equalTo: statisticCard.leadingAnchor, constant: 1),
            labelsStackView.trailingAnchor.constraint(equalTo: statisticCard.trailingAnchor, constant: -1),
            labelsStackView.bottomAnchor.constraint(equalTo: statisticCard.bottomAnchor, constant: -1)
        ])
        return statisticCard
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        borderGradient?.frame = statisticCard.bounds
    }
}
