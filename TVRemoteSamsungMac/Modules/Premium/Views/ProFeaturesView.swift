
import UIKit

class ProFeaturesView: UIView {
    private class FeatureView: UIView {

        // UI Components remain the same
//        private let iconImageView: UIImageView = {
//            let imageView = UIImageView()
//            imageView.translatesAutoresizingMaskIntoConstraints = false
//            imageView.contentMode = .scaleAspectFit
//            imageView.tintColor = .white
//            return imageView
//        }()

        private let titleLabel: UILabel = {
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.font = UIFont.appFont(ofSize: 16)
            label.textColor = .white
            return label
        }()
        
        // A stack view to manage the internal layout of the component
        private let horizontalStackView: UIStackView = {
            let stackView = UIStackView()
            stackView.translatesAutoresizingMaskIntoConstraints = false
            stackView.axis = .horizontal
            stackView.spacing = 12
            stackView.alignment = .center
            return stackView
        }()

        override init(frame: CGRect) {
            super.init(frame: frame)
            setupUI()
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        public func configure(with systemIconName: String, text: String) {
//            iconImageView.image = UIImage(systemName: systemIconName)
            titleLabel.text = text
        }

        // Updated setupUI to use the horizontalStackView
        private func setupUI() {
            // Add the icon and label to our new stack view
//            horizontalStackView.addArrangedSubview(iconImageView)
            horizontalStackView.addArrangedSubview(titleLabel)

            // Add the stack view to this view
            addSubview(horizontalStackView)
            horizontalStackView.equalToSuperView()

            // Set constraints for the components
            NSLayoutConstraint.activate([
                // Constrain the icon to a fixed size
//                iconImageView.widthAnchor.constraint(equalToConstant: 26),
//                iconImageView.heightAnchor.constraint(equalToConstant: 26),
            ])
        }
    }

    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        return stackView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        let feature1 = FeatureView()
        feature1.configure(with: "sparkles.square.filled.on.square", text: "📺 Multiple TV Support")

        let feature2 = FeatureView()
        feature2.configure(with: "hand.raised.slash.fill", text: "🖱️ Responsive Touchpad")

        let feature3 = FeatureView()
        feature3.configure(with: "photo.on.rectangle.angled", text: "⌨️ Keyboard Support")
        
        let feature4 = FeatureView()
        feature4.configure(with: "line.3.horizontal.decrease.circle.fill", text: "📱 Launch TV Apps from iPhone")
        
        let feature5 = FeatureView()
        feature5.configure(with: "square.and.arrow.up.on.square.fill", text: "✏️ Full Access To All Remote Features")

        mainStackView.addArrangedSubview(feature1)
        mainStackView.addArrangedSubview(feature2)
        mainStackView.addArrangedSubview(feature3)
        mainStackView.addArrangedSubview(feature4)
        mainStackView.addArrangedSubview(feature5)

        addSubview(mainStackView)
        mainStackView.equalToSuperView()
    }
}
