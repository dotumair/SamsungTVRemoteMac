
import Foundation
import FirebaseRemoteConfig

class FRConfigService {
    static let shared = FRConfigService()
    
    private let remoteConfig = RemoteConfig.remoteConfig()

    private init() {
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 1800
        remoteConfig.configSettings = settings
        remoteConfig.setDefaults(fromPlist: "FRConfig")
    }
    
    func activate() {
        remoteConfig.fetchAndActivate()
    }
    
    func purchaseScreenVariation() -> String {
        return remoteConfig["FR_Purchase_Variation"].stringValue
    }
}
