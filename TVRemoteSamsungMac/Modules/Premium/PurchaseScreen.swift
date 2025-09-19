
import UIKit
import BottomPopup
import StoreKit
import ProgressHUD

class PurchaseScreen: UIViewController {
  
    var selectedPurchase: InAppItem? = nil
    var availablePurchases: [InAppItem] = []

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.appFont(ofSize: 34.dp, weight: .bold)
        label.textColor = UIColor.foreground
        label.textAlignment = .left
        label.numberOfLines = 0
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 2
        paragraphStyle.alignment = .center

        let attributedString = NSMutableAttributedString(string: "Premium", attributes: [NSAttributedString.Key.paragraphStyle : paragraphStyle])
        let secondString = NSAttributedString(string: "\nSAMSUNG TV Remote", attributes: [
            NSAttributedString.Key.foregroundColor: UIColor.white,
            NSAttributedString.Key.paragraphStyle: paragraphStyle
        ])
        attributedString.append(secondString)
        label.attributedText = attributedString
        
        return label
    }()
    
    private lazy var enableTrialView: TrialSwitchView = {
        let view = TrialSwitchView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 30.dp
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.borderWidth = 2
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 10.dp
        layout.minimumInteritemSpacing = 0
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PlanCell.self, forCellWithReuseIdentifier: PlanCell.identifier)
        collectionView.showsVerticalScrollIndicator = false
        collectionView.backgroundColor = .clear
        return collectionView
    }()
    
    private lazy var continueButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Continue", for: .normal)
        button.titleLabel?.font = UIFont.appFont(ofSize: 22.dp, weight: .semibold)
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.4
        button.titleLabel?.lineBreakMode = .byClipping
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12.dp, bottom: 0, right: 12.dp)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor.foreground
        button.layer.cornerRadius = 30.dp
        button.clipsToBounds = true
        return button
    }()
    
    private let featureView: ProFeaturesView = {
        let view = ProFeaturesView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        return view
    }()
    
    private lazy var bottomView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        return view
    }()


    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.background

        setupTopBarViews()
        setupBottomView()
        setupPlans()
        
        if let trialPurchase = InAppItem(rawValue: CLConfigService.shared.defaultTrialPurchase) {
            if trialPurchase == .weeklyTrial {
                self.selectedPurchase = .yearly
                self.availablePurchases = [.weeklyTrial, .yearly]
            } else {
                self.selectedPurchase = .weekly
                self.availablePurchases = [.weekly, .yearlyTrial]
            }
        } else {
            self.selectedPurchase = .weekly
            self.availablePurchases = [.weekly, .yearly]
        }
        self.updateContinuButtonText()
        self.collectionView.reloadData()
    }

    private func setupTopBarViews() {
        let iconImageView = UIImageView(image: UIImage(named: "paywall_bg"))
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        view.insertSubview(iconImageView, at: 0)
        iconImageView.equalToSuperView()

        let closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        let configuration = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)
        let xmarkImage = UIImage(systemName: "xmark", withConfiguration: configuration)
        closeButton.setImage(xmarkImage, for: .normal)
        closeButton.tintColor = .white
        closeButton.backgroundColor = UIColor.clear
        closeButton.layer.cornerRadius = 10
        closeButton.layer.borderWidth = 1.0
        closeButton.layer.borderColor = UIColor.white.cgColor
        closeButton.clipsToBounds = true
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        
//        let restoreButton = UIButton(type: .system)
//        restoreButton.translatesAutoresizingMaskIntoConstraints = false
//        restoreButton.setTitle("Restore Purchase", for: .normal)
//        restoreButton.setTitleColor(.white, for: .normal) // Text color
//        restoreButton.backgroundColor = UIColor.clear
//        restoreButton.layer.cornerRadius = 10 // Rounded corners
//        restoreButton.layer.borderWidth = 1.0
//        restoreButton.layer.borderColor = UIColor(hex: "242426").cgColor
//        restoreButton.clipsToBounds = true
//        restoreButton.titleLabel?.font = UIFont.appFont(ofSize: 16.dp, weight: .medium)
//        view.addSubview(restoreButton)
        
//        restoreButton.addConstraints(top: .equalToWithOffset(view.safeAreaLayoutGuide.snp.top, 10), right: .equalToSuperView(-16), width: .equalTo(160.dp), height: .equalTo(40.dp))
        
        view.addSubview(titleLabel)
        view.addSubview(featureView)
        
        closeButton.addConstraints(top: .equalToWithOffset(view.safeAreaLayoutGuide.snp.top, 20), left: .equalToSuperView(16), width: .equalTo(40.dp), height: .equalTo(40.dp))

        titleLabel.addConstraints(top: .equalToWithOffset(view.safeAreaLayoutGuide.snp.top, 200.dp), left: .equalToSuperView(20), right: .equalToSuperView(-20))
        
        featureView.addConstraints(top: .equalToWithOffset(titleLabel.snp.bottom, 10), left: .equalToSuperView(60), right: .equalToSuperView(-40), height: .equalTo(180))
    }
    
    private func setupPlans() {
        view.addSubview(collectionView)
        collectionView.addConstraints(top: .equalToWithOffset(featureView.snp.bottom, 40), left: .equalToSuperView(20), right: .equalToSuperView(-20), bottom: .equalToWithOffset(bottomView.snp.top, -10))
        collectionView.reloadData()
    }
    
    private func setupBottomView() {
        let viewAllButton = UIButton(type: .system)
        viewAllButton.translatesAutoresizingMaskIntoConstraints = false
        viewAllButton.setTitle("View All Plans", for: .normal)
        viewAllButton.setTitleColor(UIColor.white, for: .normal)
        viewAllButton.titleLabel?.font = UIFont.appFont(ofSize: 16.dp, weight: .semibold)
        viewAllButton.addTarget(self, action: #selector(viewAllPlansTapped), for: .touchUpInside)
        
        let privacyButton = UIButton(type: .system)
        privacyButton.translatesAutoresizingMaskIntoConstraints = false
        privacyButton.setTitle("Privacy Policy", for: .normal)
        privacyButton.setTitleColor(UIColor.white, for: .normal)
        privacyButton.titleLabel?.font = UIFont.appFont(ofSize: 14.dp, weight: .regular)
        privacyButton.addTarget(self, action: #selector(privacyPolicyTapped), for: .touchUpInside)
        
        let restoreButton = UIButton(type: .system)
        restoreButton.translatesAutoresizingMaskIntoConstraints = false
        restoreButton.setTitle("Restore Purchases", for: .normal)
        restoreButton.setTitleColor(UIColor.white, for: .normal)
        restoreButton.titleLabel?.font = UIFont.appFont(ofSize: 14.dp, weight: .semibold)
        restoreButton.addTarget(self, action: #selector(restorePurchaseButtonTapped), for: .touchUpInside)

        let termsButton = UIButton(type: .system)
        termsButton.translatesAutoresizingMaskIntoConstraints = false
        termsButton.setTitle("Terms of Service", for: .normal)
        termsButton.setTitleColor(UIColor.white, for: .normal)
        termsButton.titleLabel?.font = UIFont.appFont(ofSize: 14.dp, weight: .regular)
        termsButton.addTarget(self, action: #selector(termsOfServiceTapped), for: .touchUpInside)

        // Horizontal Stack View for Privacy Policy and Terms of Service
        let linksStackView = UIStackView(arrangedSubviews: [privacyButton, restoreButton, termsButton])
        linksStackView.translatesAutoresizingMaskIntoConstraints = false
        linksStackView.axis = .horizontal
        linksStackView.distribution = .fillEqually
        
        [enableTrialView, continueButton, viewAllButton, linksStackView].forEach({bottomView.addSubview($0)})
        
        enableTrialView.addConstraints(top: .equalToSuperView(0), left: .equalToSuperView(20), right: .equalToSuperView(-20), height: .equalTo(60.dp))
        
        continueButton.addConstraints(top: .equalToWithOffset(enableTrialView.snp.bottom, 20), left: .equalToSuperView(20), right: .equalToSuperView(-20), height: .equalTo(60.dp))
        
        viewAllButton.addConstraints(top: .equalToWithOffset(continueButton.snp.bottom, 4), left: .equalToSuperView(20), right: .equalToSuperView(-20))
        linksStackView.addConstraints(left: .equalToSuperView(0), right: .equalToSuperView(-0), bottom: .equalToSuperView(-20))
        
        view.addSubview(bottomView)
        bottomView.addConstraints(left: .equalToSuperView(0), right: .equalToSuperView(0), bottom: .equalToSuperView(0), height: .equalTo(235.dp))
        
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        enableTrialView.action = { [weak self] isEnabled in
            guard let self = self else { return }
            selectedPurchase = getTrialProduct(hasTrial: isEnabled)
            updateContinuButtonText()
            collectionView.reloadData()
        }
    }
    
    // MARK: - Button Actions
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    private func getTrialProduct(hasTrial: Bool) -> InAppItem? {
        for product in [availablePurchases.first, availablePurchases.last].compactMap({ $0 }) {
            let hasProductTrial = !InAppService.shared.getTrialDays(for: product).isEmpty
            if hasTrial == hasProductTrial {
                return product
            }
        }
        return nil
    }

    @objc private func restorePurchaseButtonTapped() {
        guard InAppService.shared.productsLoaded else { return }
        ProgressHUD.animate("Please wait")
        InAppService.shared.restore { result in
            DispatchQueue.main.async {
                switch result {
                case .success(_:):
                    ProgressHUD.succeed("Restore Successful")
                    self.dismiss(animated: true)
                    break
                case .failure(let error):
                    ProgressHUD.failed(error.localizedDescription)
                    break
                }
            }
        }
    }
    
    @objc private func continueTapped() {
        guard let selectedPurchase = selectedPurchase else { return }
        ProgressHUD.animate("Please Wait")
        InAppService.shared.buy(id: selectedPurchase) { result in
            switch result {
            case .success(_):
                DispatchQueue.main.async {
                    ProgressHUD.succeed()
                    self.dismiss(animated: true)
                }
                break
            case .failure(let failure):
                ProgressHUD.failed(failure.localizedDescription)
                break
            }
        }
    }

    @objc private func viewAllPlansTapped() {
        let vc = AllPurchasesScreen()
        self.present(vc, animated: true)
//        let vc = SubscriptionPopupVC()
//        vc.popupDelegate = self
//        self.present(vc, animated: true)
    }

    @objc private func privacyPolicyTapped() {
        if let url = URL(string: URLs.privacy) {
            UIApplication.shared.open(url)
        }
    }

    @objc private func termsOfServiceTapped() {
        if let url = URL(string: URLs.terms) {
            UIApplication.shared.open(url)
        }
    }
    
    func updateContinuButtonText() {
        guard let selectedPurchase = selectedPurchase else { return }
        let trial = InAppService.shared.getTrialDays(for: selectedPurchase)
        if trial.isEmpty {
            enableTrialView.enableSwitch.isOn = false
            continueButton.setTitle("Continue", for: .normal)
        } else {
            enableTrialView.enableSwitch.isOn = true
            continueButton.setTitle(trial, for: .normal)
        }
        collectionView.reloadData()
    }
}

extension PurchaseScreen: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return availablePurchases.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 60.dp)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedPurchase = availablePurchases[indexPath.item]
        updateContinuButtonText()
        collectionView.reloadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PlanCell.identifier, for: indexPath) as! PlanCell
        let purchase = availablePurchases[indexPath.item]
        cell.setupCell(with: purchase, isSelected: purchase == selectedPurchase)
        return cell
    }
}

extension PurchaseScreen: BottomPopupDelegate {
    func bottomPopupDidDismiss() {
        if InAppService.shared.isProUser {
            self.dismiss(animated: true)
        }
    }
}
