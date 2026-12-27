import UIKit

final class OnboardingViewController: UIPageViewController {
    private let viewModel: OnboardingViewModel
    private let pages: [OnboardingPageViewController]
    private let pageControl = UIPageControl()
    private let finishButton = UIButton.primary(title: "Вот это технологии!")

    init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
        pages = viewModel.pages.map { OnboardingPageViewController(page: $0) }
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupPages()
        bindViewModel()
        setupControls()
        setupConstraints()
    }

    private func setupPages() {
        dataSource = self
        delegate = self
        pageControl.numberOfPages = pages.count
        displayPage(viewModel.currentPage, animated: false)
    }

    private func bindViewModel() {
        viewModel.onPageChange = { [weak self] index in
            self?.displayPage(index, animated: true)
        }
    }

    private func setupControls() {
        pageControl.currentPageIndicatorTintColor = .trackerBlack
        pageControl.pageIndicatorTintColor = .trackerBlack.withAlphaComponent(0.3)
        pageControl.addTarget(self, action: #selector(selectPage), for: .valueChanged)

        finishButton.backgroundColor = .trackerBlack
        finishButton.setTitleColor(.white, for: .normal)
        finishButton.addTarget(self, action: #selector(finish), for: .touchUpInside)

        for item in [finishButton, pageControl] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            finishButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            finishButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            finishButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: finishButton.topAnchor, constant: -12)
        ])
    }

    @objc private func finish() {
        viewModel.finish()
    }

    @objc private func selectPage() {
        viewModel.selectPage(pageControl.currentPage)
    }

    private func displayPage(_ index: Int, animated: Bool) {
        pageControl.currentPage = index
        let current = pages.firstIndex { $0 === viewControllers?.first }
        guard current != index else { return }
        let direction: NavigationDirection = index < (current ?? 0) ? .reverse : .forward
        setViewControllers([pages[index]], direction: direction, animated: animated)
    }
}

extension OnboardingViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        guard let index = pages.firstIndex(where: { $0 === viewController }), index > 0 else { return nil }
        return pages[index - 1]
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        guard let index = pages.firstIndex(where: { $0 === viewController }), index + 1 < pages.count else { return nil }
        return pages[index + 1]
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard completed, let index = pages.firstIndex(where: { $0 === viewControllers?.first }) else { return }
        viewModel.selectPage(index)
    }
}

private final class OnboardingPageViewController: UIViewController {
    private let page: OnboardingViewModel.Page

    init(page: OnboardingViewModel.Page) {
        self.page = page
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let image = UIImage(resource: page.background == .blue ? .onboardingBlue : .onboardingPink)
        let background = UIImageView(image: image)
        background.contentMode = .scaleAspectFill
        background.clipsToBounds = true

        let label = UILabel()
        label.text = page.text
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
