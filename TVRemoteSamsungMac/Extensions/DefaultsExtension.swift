
import Foundation
import UIKit

extension UserDefaults {
    var vibrationEnabled: Bool {
        get {
            return value(forKey: #function) as? Bool ?? true
        }
        set {setValue(newValue, forKey: #function)}
    }
    
    var lastSavedIPAddress: String? {
        get {
            return value(forKey: #function) as? String
        }
        set {setValue(newValue, forKey: #function)}
    }
    
    var lastSavedAuthToken: String? {
        get {
            return value(forKey: #function) as? String
        }
        set {setValue(newValue, forKey: #function)}
    }
}
