import UIKit
import MapLibre

/// Animate only the artwork, keeping the map's annotation position fixed.
final class PelletAnnotationView: MLNAnnotationView {
    private let dot = CALayer()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        bounds = CGRect(x: 0, y: 0, width: 32, height: 32)
        dot.frame = CGRect(x: 10, y: 10, width: 12, height: 12)
        dot.cornerRadius = 6
        dot.backgroundColor = UIColor.systemYellow.cgColor
        dot.borderColor = UIColor.white.cgColor
        dot.borderWidth = 2
        dot.shadowColor = UIColor.systemYellow.cgColor
        dot.shadowOffset = .zero
        dot.shadowRadius = 5
        dot.shadowOpacity = 0.65
        dot.shadowPath = UIBezierPath(ovalIn: dot.bounds).cgPath
        layer.addSublayer(dot)
        scalesWithViewingDistance = false
        rotatesToMatchCamera = false
        NotificationCenter.default.addObserver(self, selector: #selector(updatePulse),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(updatePulse),
            name: UIApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(stopPulse),
            name: UIApplication.willResignActiveNotification, object: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        updatePulse()
    }

    @objc private func stopPulse() {
        dot.removeAnimation(forKey: "pellet-pulse")
    }

    @objc private func updatePulse() {
        stopPulse()
        guard window != nil, !UIAccessibility.isReduceMotionEnabled,
              UIApplication.shared.applicationState == .active else { return }
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.fromValue = 1
        pulse.toValue = 1.7
        pulse.duration = 0.65
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        dot.add(pulse, forKey: "pellet-pulse")
    }

    deinit { NotificationCenter.default.removeObserver(self) }
}
