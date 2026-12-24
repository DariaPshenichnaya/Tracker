import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.tintColor = .trackerBlue
        let key = "hasCompletedOnboarding"
        if UserDefaults.standard.bool(forKey: key) {
            window.rootViewController = MainTabBarController()
        } else {
            let onboarding = OnboardingViewController()
            onboarding.onFinish = { [weak window] in
                UserDefaults.standard.set(true, forKey: key)
                window?.rootViewController = MainTabBarController()
            }
            window.rootViewController = onboarding
        }
        self.window = window
        window.makeKeyAndVisible()
    }
}
