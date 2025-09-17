
import UIKit

class TouchpadView: UIView {
    
    @IBInspectable var cornerRadius: CGFloat = 0 {
        didSet {
            setNeedsLayout()
        }
    }
    
    private let unlockContentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    var panGesture: UIPanGestureRecognizer? = nil
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        layer.cornerRadius = cornerRadius
        
        layer.sublayers?.filter({$0.name == "CAShapeLayer"}).forEach({$0.removeFromSuperlayer()})
        addInnerShadow(to: self, color: UIColor.black.withAlphaComponent(0.9), opacity: 1.0, cornerRadius: cornerRadius)
    }
    
    // MARK: - Private Setup Methods
    
    /// Sets up the initial view hierarchy and layers.
    private func setupView() {
        // The main background of the view is clear, as the shape layers will provide the color.
        backgroundColor = UIColor(hex: "131313")
        
        setupUnlockContentView()
        if InAppService.shared.isProUser {
            addPanGestureRecognizer()
        }
        setupNotifications()
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(purchaseListener), name: InAppState.success, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(purchaseListener), name: InAppState.failed, object: nil)
    }
    
    @objc private func purchaseListener() {
        if InAppService.shared.isProUser {
            unlockContentView.isHidden = true
            addPanGestureRecognizer()
        } else {
            unlockContentView.isHidden = false
            removePanGestureRecognizer()
        }
    }
    
    private func setupUnlockContentView() {
        let lockImageView = UIImageView()
        lockImageView.translatesAutoresizingMaskIntoConstraints = false
        // Using an SF Symbol for the lock icon
        let config = UIImage.SymbolConfiguration(pointSize: 32, weight: .light)
        lockImageView.image = UIImage(systemName: "lock.fill", withConfiguration: config)
        lockImageView.tintColor = .white
        lockImageView.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Unlock with Premium"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.appFont(ofSize: 17, weight: .semibold)
        titleLabel.textAlignment = .center

        let unlockButton = GradientButton(type: .system)
        unlockButton.addInnerShadow = false
        unlockButton.translatesAutoresizingMaskIntoConstraints = false
        unlockButton.setTitle("UNLOCK", for: .normal)
        unlockButton.titleLabel?.font = UIFont.appFont(ofSize: 16, weight: .medium)
        unlockButton.setTitleColor(.white, for: .normal)
        unlockButton.layer.cornerRadius = 22 // Half of the height for a perfect pill shape
        unlockButton.layer.masksToBounds = true
        unlockButton.addTarget(self, action: #selector(unlockButtonTapped), for: .touchUpInside)

        self.addSubview(unlockContentView)
        unlockContentView.equalToSuperView()
        
        [lockImageView, titleLabel, unlockButton].forEach({unlockContentView.addSubview($0)})
        
        titleLabel.addConstraints(centerX: .equalToSuperView(), centerY: .equalToSuperView())
        lockImageView.addConstraints(bottom: .equalToWithOffset(titleLabel.snp.top, -10), centerX: .equalToSuperView(), width: .equalTo(50), height: .equalTo(50))
        unlockButton.addConstraints(top: .equalToWithOffset(titleLabel.snp.bottom, 10), centerX: .equalToSuperView(), width: .equalTo(100), height: .equalTo(44))
        
        unlockContentView.isHidden = InAppService.shared.isProUser
    }
    
    private func addPanGestureRecognizer() {
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(panGesture!)
    }
    
    private func removePanGestureRecognizer() {
        guard let gesture = panGesture else { return }
        removeGestureRecognizer(gesture)
    }
    
    @objc func unlockButtonTapped() {
        self.parentViewController?.presentInAppScreen()
    }
    
    // The selector method that will be called when the gesture changes
    @objc private func handlePan(_ sender: UIPanGestureRecognizer) {
        // We only care about the end of the gesture
        guard sender.state == .ended else { return }
        
        // Get the total translation of the gesture
        let translation = sender.translation(in: self)
        let horizontalTranslation = translation.x
        let verticalTranslation = translation.y
        
        // Set a minimum threshold for the swipe to be recognized
        let threshold: CGFloat = 10.0
        
        // Check if the movement was significant enough
        if abs(horizontalTranslation) > threshold || abs(verticalTranslation) > threshold {
            if abs(horizontalTranslation) > abs(verticalTranslation) {
                // Horizontal swipe is dominant
                let direction: TVRemoteCommand.Params.ControlKey = horizontalTranslation > 0 ? .right : .left
                AppButtonsClickManager.shared.handleClick(for: ButtonsType.others) {
                    TVHelper.shared.sendCommand(direction)
                } limitAction: {
                    if let parent = self.parentViewController as? RemoteVC {
                        parent.buttonsLimitReached(for: ButtonsType.circular)
                    }
                }
            } else {
                // Vertical swipe is dominant
                let direction: TVRemoteCommand.Params.ControlKey = verticalTranslation > 0 ? .down : .up
                AppButtonsClickManager.shared.handleClick(for: ButtonsType.others) {
                    TVHelper.shared.sendCommand(direction)
                } limitAction: {
                    if let parent = self.parentViewController as? RemoteVC {
                        parent.buttonsLimitReached(for: ButtonsType.circular)
                    }
                }
            }
        } else {
            // No significant swipe detected
            print("No significant swipe")
        }
    }
    
    private func addInnerShadow(to view: UIView,
                                color: UIColor = .black,
                                offset: CGSize = .zero,
                                radius: CGFloat = 5.0,
                                opacity: Float = 0.5,
                                cornerRadius: CGFloat = 0) {
        
        let shadowLayer = CAShapeLayer()
        shadowLayer.name = "CAShapeLayer"
        shadowLayer.frame = view.bounds
        
        // Create a larger path that surrounds the view
        let inset: CGFloat = -radius * 2
        let outerPath = UIBezierPath(roundedRect: view.bounds.insetBy(dx: inset, dy: inset), cornerRadius: cornerRadius)
        
        // Create a smaller path the size of the view (inner cutout)
        let innerPath = UIBezierPath(roundedRect: view.bounds, cornerRadius: cornerRadius)
        
        // Append the inner path to the outer (reversed so it creates a "hole")
        outerPath.append(innerPath)
        outerPath.usesEvenOddFillRule = true
        
        shadowLayer.path = outerPath.cgPath
        shadowLayer.fillRule = .evenOdd
        shadowLayer.fillColor = color.cgColor
        shadowLayer.opacity = opacity
        
        // Add blur using shadow properties
        shadowLayer.shadowColor = color.cgColor
        shadowLayer.shadowOffset = offset
        shadowLayer.shadowRadius = radius
        shadowLayer.shadowOpacity = 1.0
        
        view.layer.addSublayer(shadowLayer)
    }
}
