
import Foundation
import FirebaseDatabase

class CLConfigService {
    static let shared = CLConfigService()
    
    private var buttonLimits: [ButtonsType: Int] = [:]
    
    var defaultTrialPurchase = ""
    var allPurchasesCount = 2

    func fetchConfigs() {
        Database.database().reference().child("config/mac").observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            
            self.defaultTrialPurchase = snapshot.childSnapshot(forPath: "defaultTrialPurchase").value as? String ?? ""
            self.allPurchasesCount = snapshot.childSnapshot(forPath: "allPurchasesCount").value as? Int ?? 3
            
            // Create a temporary dictionary to hold the new limits.
            var newLimits: [ButtonsType: Int] = [:]

            if let limitsDict = snapshot.childSnapshot(forPath: "buttonLimits").value as? [String: Any] {
                for buttonType in ButtonsType.allCases {
                    // Try to get the limit for the current button type from the dictionary.
                    if let limit = limitsDict[buttonType.rawValue] as? Int {
                        newLimits[buttonType] = limit
                    } else {
                        // Log a warning if a limit for a button type is missing.
                        print("Warning: Limit for \(buttonType.rawValue) not found in database.")
                    }
                }
            }
            
            // Update the main limits dictionary.
            self.buttonLimits = newLimits
        }
    }
    
    func getButtonLimit(for type: ButtonsType) -> Int {
        return buttonLimits[type] ?? 1
    }
}
