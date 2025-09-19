
import UIKit
import StoreKit
import ProgressHUD
import BottomPopup

class AllPurchasesScreen: BottomPopupViewController {
    
    override var popupHeight: CGFloat {
        return 500
    }
    
    private var selectedPurchase: InAppItem = .weekly {
        didSet {
            let trial = InAppService.shared.getTrialDays(for: selectedPurchase)
            let title = trial.isEmpty ? "CONTINUE" : trial
            let font = trial.isEmpty ? UIFont.appFont(ofSize: 24, weight: .semibold) : UIFont.appFont(ofSize: 18, weight: .semibold)
            continueButton.setTitle(title, for: .normal)
            continueButton.titleLabel?.font = font
        }
    }
    
    private let dragHandleView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .lightGray
        view.layer.cornerRadius = 3
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Choose a plan"
        label.font = UIFont.appFont(ofSize: 24, weight: .semibold)
        label.textAlignment = .center
        return label
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        return UICollectionView(frame: .zero, collectionViewLayout: layout)
    }()

    private let continueButton: UIButton = {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("CONTINUE", for: .normal)
        button.backgroundColor = UIColor.foreground
        button.tintColor = .white
        button.titleLabel?.font = UIFont.appFont(ofSize: 24, weight: .semibold)
        button.layer.cornerRadius = 30
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.background
        
        setupViews()
        setupContinueButton()
        setupCollectionView()
        
        DispatchQueue.main.async {
            self.selectedPurchase = .weekly
        }
    }
    
    private func setupViews() {
        // Drag Handle
        view.addSubview(dragHandleView)
        NSLayoutConstraint.activate([
            dragHandleView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            dragHandleView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dragHandleView.widthAnchor.constraint(equalToConstant: 60),
            dragHandleView.heightAnchor.constraint(equalToConstant: 6)
        ])

        // Title Label
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: dragHandleView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
        
        let temp = UIView()
        temp.translatesAutoresizingMaskIntoConstraints = false
        temp.backgroundColor = UIColor.background
        self.view.addSubview(temp)
        temp.addConstraints(left: .equalToSuperView(0), right: .equalToSuperView(0), bottom: .equalToSuperView(0), height: .equalTo(50))
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            temp.transform = temp.transform.translatedBy(x: 0, y: 50)
        }
    }

    private func setupCollectionView() {
        collectionView.showsVerticalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PlanCell.self, forCellWithReuseIdentifier: PlanCell.identifier)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        collectionView.addConstraints(top: .equalToWithOffset(titleLabel.snp.bottom, 20), left: .equalToSuperView(16), right: .equalToSuperView(-16), bottom: .equalToWithOffset(continueButton.snp.top, -20))
    }

    private func setupContinueButton() {
        continueButton.addTarget(self, action: #selector(continueButtonPressed(_:)), for: .touchUpInside)
        view.addSubview(continueButton)
        continueButton.addConstraints(left: .equalToSuperView(20), right: .equalToSuperView(-20), bottom: .equalToWithOffset(view.safeAreaLayoutGuide.snp.bottom, 1), height: .equalTo(60))
    }
    
    @objc func continueButtonPressed(_ sender: UIButton) {
        ProgressHUD.animate("Please wait...")
        
        InAppService.shared.buy(id: selectedPurchase) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(_:):
                    ProgressHUD.succeed()
                    self.dismiss(animated: true)
                    break
                case .failure(let error):
                    ProgressHUD.failed(error.localizedDescription)
                    break
                }
            }
        }
    }
}

extension AllPurchasesScreen: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return CLConfigService.shared.allPurchasesCount
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PlanCell.identifier, for: indexPath) as? PlanCell else {
            return UICollectionViewCell()
        }
        let plan = InAppItem.allPurchases[indexPath.item]
        cell.setupCell(with: plan, isSelected: plan == selectedPurchase)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedPurchase = InAppItem.allPurchases[indexPath.item]
        collectionView.reloadData()
        collectionView.scrollToItem(at: indexPath, at: .top, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 60.dp)
    }
}
