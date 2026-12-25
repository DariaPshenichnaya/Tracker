import UIKit

final class OnboardingViewController: UIPageViewController {
    var onFinish: (() -> Void)?

    private let pages = [
        OnboardingPage(image: UIImage(resource: .onboardingBlue), text: "Отслеживайте только\nто, что хотите"),
        OnboardingPage(image: UIImage(resource: .onboardingPink), text: "Даже если это не литры\nводы и йога")
    ]
    private let pageControl = UIPageControl()

    init() {
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        dataSource = self
        delegate = self
        setViewControllers([pages[0]], direction: .forward, animated: false)
        pageControl.numberOfPages = pages.count
        pageControl.currentPageIndicatorTintColor = .trackerBlack
        pageControl.pageIndicatorTintColor = .trackerBlack.withAlphaComponent(0.3)
        pageControl.addTarget(self, action: #selector(selectPage), for: .valueChanged)

        let button = UIButton.primary(title: "Вот это технологии!")
        button.backgroundColor = .trackerBlack
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(finish), for: .touchUpInside)

        for item in [button, pageControl] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -12)
        ])
    }

    @objc private func finish() {
        onFinish?()
    }

    @objc private func selectPage() {
        let index = pageControl.currentPage
        let direction: NavigationDirection = index == 0 ? .reverse : .forward
        setViewControllers([pages[index]], direction: direction, animated: true)
    }
}

extension OnboardingViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        viewController === pages.last ? pages.first : nil
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        viewController === pages.first ? pages.last : nil
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard completed else { return }
        pageControl.currentPage = viewControllers?.first === pages.first ? 0 : 1
    }
}

private final class OnboardingPage: UIViewController {
    private let image: UIImage
    private let text: String

    init(image: UIImage, text: String) {
        self.image = image
        self.text = text
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let background = UIImageView(image: image)
        background.contentMode = .scaleAspectFill
        background.clipsToBounds = true

        let label = UILabel()
        label.text = text
        label.textColor = .trackerBlack
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.numberOfLines = 2
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.75
        for item in [background, label] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        NSLayoutConstraint.activate([
            background.topAnchor.constraint(equalTo: view.topAnchor),
            background.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            background.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 30),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12)
        ])
    }
}
