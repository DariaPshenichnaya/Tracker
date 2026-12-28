import UIKit

enum SystemImage {
    static let pin = UIImage(systemName: "pin.fill")
    static let checkmark = UIImage(systemName: "checkmark")
    static let plus = UIImage(systemName: "plus")
    static let chevronRight = UIImage(systemName: "chevron.right")
}

extension UIColor {
    convenience init(rgb: Int32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }

    var rgb: Int32 {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: nil)
        return Int32((red * 255).rounded()) << 16
            | Int32((green * 255).rounded()) << 8
            | Int32((blue * 255).rounded())
    }

    static let trackerBlack = UIColor(red: 26/255, green: 27/255, blue: 34/255, alpha: 1)
    static let trackerBlue = UIColor(resource: .launchBackground)
    static let trackerGray = UIColor(red: 174/255, green: 175/255, blue: 180/255, alpha: 1)
    static let trackerRed = UIColor(red: 245/255, green: 107/255, blue: 108/255, alpha: 1)
    static let trackerBackground = UIColor { $0.userInterfaceStyle == .dark ? .trackerBlack : .white }
    static let trackerText = UIColor { $0.userInterfaceStyle == .dark ? .white : .trackerBlack }
    static let trackerField = UIColor { traits in
        let lightGray = UIColor(red: 230/255, green: 232/255, blue: 235/255, alpha: 1)
        return traits.userInterfaceStyle == .dark ? .trackerGray.withAlphaComponent(0.3) : lightGray.withAlphaComponent(0.3)
    }
}

extension UIViewController {
    func showStorageError(_ title: String) {
        let alert = UIAlertController(title: title, message: String(localized: "error.retry"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "error.ok"), style: .default))
        present(alert, animated: true)
    }
}

extension UILabel {
    static func formHeading(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .trackerText
        label.accessibilityTraits = .header
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }
}

extension UIButton {
    static func primary(title: String) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.trackerBackground, for: .normal)
        button.setTitleColor(.white, for: .disabled)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .trackerText
        button.layer.cornerRadius = 16
        button.heightAnchor.constraint(equalToConstant: 60).isActive = true
        return button
    }
}
