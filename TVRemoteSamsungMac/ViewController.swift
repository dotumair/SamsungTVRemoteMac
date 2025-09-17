
import UIKit
import Dynamic

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
            self.gotoMain()
        })
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
#if targetEnvironment(macCatalyst)
        Dynamic(self.view.window?.nsWindow).standardWindowButton(2).isEnabled = false
#endif
    }
    
    private func gotoMain() {
        #if DEBUG
//        UserDefaults.standard.removeObject(forKey: "firstLaunch")
        #endif
        let firstLaunch = UserDefaults.standard.value(forKey: "firstLaunch") as? Int ?? 0
        if firstLaunch == 0 {
            setOnboardingWindowSize()
            UserDefaults.standard.set(1, forKey: "firstLaunch")
            UserDefaults.standard.synchronize()
            
            let vc = OnboardingController()
            self.navigationController?.setViewControllers([vc], animated: true)
        } else {
            setMainWindowSize()
            let vc = MainVC.initController(from: Storyboards.Main)
            self.navigationController?.setViewControllers([vc], animated: true)
        }
    }
    
    func setMainWindowSize() {
        #if targetEnvironment(macCatalyst)
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
         .forEach { ws in
             ws.sizeRestrictions?.minimumSize = AppConstraints.mainSize
             ws.sizeRestrictions?.maximumSize = AppConstraints.mainSize
        }
        #endif
    }
    
    func setOnboardingWindowSize() {
        #if targetEnvironment(macCatalyst)
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
         .forEach { ws in
             ws.sizeRestrictions?.minimumSize = AppConstraints.onboardingSize
             ws.sizeRestrictions?.maximumSize = AppConstraints.onboardingSize
        }
        #endif
    }
}
