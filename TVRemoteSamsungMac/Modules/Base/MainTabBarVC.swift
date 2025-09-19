
import UIKit
import Combine
import ProgressHUD
import SwiftUI

class MainVC: UIViewController {
    @IBOutlet weak var segmentio: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    
    private let remoteController = RemoteVC.initController(from: Storyboards.Remote)
    private let appsController = AppsVC.initController(from: Storyboards.Remote)
    private let settingController = SettingsVC.initController(from: Storyboards.Settings)
    
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        TVHelper.shared.remoteStatusPublisher.receive(on: DispatchQueue.main).sink { result in
            switch result {
            case .disconnected:
                if let topViewController = UIApplication.topViewController() {
                    let vc = NoDevicesVC()
                    let presenter = NBBottomSheetController(configuration: NBBottomSheetConfiguration(sheetSize: .fixed(550)))
                    presenter.present(vc, on: topViewController)
                }
                break
            case .unauthorized:
                self.showAlert(message: "The app isn’t authorized to send commands to your TV.\nPlease try disconnecting and reconnecting your TV.")
                break
            default:
                break
            }
        }
        .store(in: &cancellables)
        
        setupCustomTabBar()
        setupScrollView()
        addChildViewControllers()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
            self.presentInAppScreen()
        })
    }
    
    private func setupCustomTabBar() {
        // 1. Create an instance of your SwiftUI view
        let customTabBar = CustomTabBar { tab in
            if let index = Tab.allCases.firstIndex(of: tab) {
                let xOffset = self.view.bounds.width * CGFloat(index)
                self.scrollView.setContentOffset(CGPoint(x: xOffset, y: 0), animated: true)
            }
        }
        
        // 2. Wrap it in a UIHostingController
        let hostingController = UIHostingController(rootView: customTabBar)
        
        // 3. Add the hosting controller as a child view controller
        addChild(hostingController)
        segmentio.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)
        
        // 4. Set up Auto Layout constraints for the tab bar's view
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.equalToSuperView()
    }
    
    private func setupScrollView() {
        scrollView.isPagingEnabled = true        // Enable paging
        scrollView.isScrollEnabled = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.bounces = false
        scrollView.delaysContentTouches = false
        scrollView.canCancelContentTouches = true
    }
    
    private func addChildViewControllers() {
        let childVCs = [remoteController, appsController, settingController]
        var previousView: UIView? = nil
        
        for vc in childVCs {
            // Add as child
            addChild(vc)
            scrollView.addSubview(vc.view)
            vc.view.translatesAutoresizingMaskIntoConstraints = false
            
            // Layout horizontally
            NSLayoutConstraint.activate([
                vc.view.topAnchor.constraint(equalTo: scrollView.topAnchor),
                vc.view.widthAnchor.constraint(equalTo: view.widthAnchor),
                vc.view.heightAnchor.constraint(equalTo: view.heightAnchor),
                vc.view.leadingAnchor.constraint(equalTo: previousView?.trailingAnchor ?? scrollView.leadingAnchor)
            ])
            
            vc.didMove(toParent: self)
            previousView = vc.view
        }
        
        // Make sure scrollView’s content size fits all child views
        if let lastView = previousView {
            lastView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor).isActive = true
        }
    }
    
}

class MainTabBarVC: UITabBarController {
    
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tabBar.backgroundColor = UIColor(hex: "141313")
        self.tabBar.tintColor = UIColor.foreground
        self.tabBar.barTintColor = UIColor.foreground
        
        TVHelper.shared.remoteStatusPublisher.receive(on: DispatchQueue.main).sink { result in
            switch result {
            case .disconnected:
                if let topViewController = UIApplication.topViewController() {
                    let vc = NoDevicesVC()
                    //                    vc.modalPresentationStyle = .fullScreen
                    topViewController.present(vc, animated: true)
                }
                break
            case .unauthorized:
                self.showAlert(message: "The app isn’t authorized to send commands to your TV.\nPlease try disconnecting and reconnecting your TV.")
                break
            default:
                break
            }
        }
        .store(in: &cancellables)
        
        DispatchQueue.main.async {
            //            self.presentInAppScreen()
            //            let vc = AllowNetworkAccessVC()
            //            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension UIApplication {
    class func topViewController(base: UIViewController? = UIApplication.shared.connectedScenes
        .compactMap { ($0 as? UIWindowScene)?.keyWindow }
        .first?.rootViewController) -> UIViewController? {
            
            if let nav = base as? UINavigationController {
                return topViewController(base: nav.visibleViewController)
            }
            
            if let tab = base as? UITabBarController {
                return topViewController(base: tab.selectedViewController)
            }
            
            if let presented = base?.presentedViewController {
                return topViewController(base: presented)
            }
            
            return base
        }
}
