//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    private let onboardingCompletedKey = "hasCompletedOnboarding"

    // MARK: - UIWindowSceneDelegate

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        setupWindow(in: windowScene)
    }

    // MARK: - Private Methods

    private func setupWindow(in windowScene: UIWindowScene) {
        let window = UIWindow(windowScene: windowScene)
        window.tintColor = .trackerBlue
        window.rootViewController = makeRootViewController()
        self.window = window
        window.makeKeyAndVisible()
    }

    private func makeRootViewController() -> UIViewController {
        if UserDefaults.standard.bool(forKey: onboardingCompletedKey) {
            return MainTabBarController()
        }
        return makeOnboardingViewController()
    }

    private func makeOnboardingViewController() -> OnboardingViewController {
        let onboardingViewController = OnboardingViewController()
        onboardingViewController.onFinish = { [weak self] in
            self?.finishOnboarding()
        }
        return onboardingViewController
    }

    private func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        window?.rootViewController = MainTabBarController()
    }
}
