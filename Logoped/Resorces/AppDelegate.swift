//
//  AppDelegate.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit
import ApphudSDK
import Amplitude

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Apphud:
        Apphud.start(apiKey: "app_wm8uhuKMtTmrUHCKWH66TusYDbM5t7")
        let idfv = UIDevice.current.identifierForVendor?.uuidString ?? ""
        Apphud.setDeviceIdentifiers(idfa: nil, idfv: idfv)

        // Amplitude:
        let amp = Amplitude.instance()
        amp.initializeApiKey("a36bc7a5a929daaac7e379c7315a0c08")
        amp.setServerZone(.EU)
        amp.trackingSessionEvents = true
        
        return true
    }
}

