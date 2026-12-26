import Foundation

final class OnboardingViewModel {
    struct Page {
        enum Background { case blue, pink }
        let background: Background
        let text: String
    }

    let pages = [
        Page(background: .blue, text: "Отслеживайте только\nто, что хотите"),
        Page(background: .pink, text: "Даже если это не литры\nводы и йога")
    ]
    private let defaults: UserDefaults
    private let completedKey = "hasCompletedOnboarding"
    private(set) var currentPage = 0
    var isCompleted: Bool { defaults.bool(forKey: completedKey) }
    var onPageChange: ((Int) -> Void)?
    var onFinish: (() -> Void)?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func selectPage(_ index: Int) {
        guard pages.indices.contains(index), index != currentPage else { return }
        currentPage = index
        onPageChange?(index)
    }

    func finish() {
        defaults.set(true, forKey: completedKey)
        onFinish?()
    }
}
