//
//  SceneDelegate.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // init for helpers
        let _ = MainHelper.shared
        let _ = IAPService.shared
        
        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .light
        
        if MainHelper.shared.isOnboardingFinished() {
            window.rootViewController = UINavigationController(rootViewController: ViewController())
        } else {
            window.rootViewController = UINavigationController(rootViewController: OnboardingViewController())
        }
        window.makeKeyAndVisible()
        
        self.window = window
    }
}

