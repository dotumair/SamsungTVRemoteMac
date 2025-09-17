
import UIKit

extension String {
    func frame(size: CGSize, font: UIFont) -> CGRect {
        let boundingBox = self.boundingRect(with: size, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [NSAttributedString.Key.font: font], context: nil)
        return boundingBox
    }
}
