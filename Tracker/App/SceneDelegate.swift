//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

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
        let viewModel = OnboardingViewModel()
        if viewModel.isCompleted { return MainTabBarController() }
        viewModel.onFinish = { [weak self] in
            self?.window?.rootViewController = MainTabBarController()
        }
        return OnboardingViewController(viewModel: viewModel)
    }
}
