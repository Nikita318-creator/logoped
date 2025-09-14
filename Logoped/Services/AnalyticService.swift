//
//  AnalyticService.swift
//  Logoped
//
//  Created by Mikita on 20.08.25.
//

import Amplitude
import AppTrackingTransparency

enum Environment {
    case prod
    case dev
}

class AnalyticService {
    static let shared = AnalyticService()
    private var isTrackingAuthorized = false

    private init() {}
    
    // todo
    let environment: Environment = .prod
    
    func logEvent(name: String, properties: [AnyHashable : Any]) {
        guard environment == .prod else { return }
        
        if !isTrackingAuthorized {
            requestTrackingAuthorization()
//            return // todo return it after test AnalyticService
        }
        
        var versionText = "V:"
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            versionText += " \(version)(\(build)) "
        }
        
        Amplitude.instance().logEvent(versionText + name, withEventProperties: properties)
    }
    
    func requestTrackingAuthorization() {
        ATTrackingManager.requestTrackingAuthorization { [weak self] status in
            switch status {
            case .authorized:
                self?.isTrackingAuthorized = true
            case .denied, .restricted, .notDetermined:
                self?.isTrackingAuthorized = false
            @unknown default:
                self?.isTrackingAuthorized = false
            }
        }
    }

}
