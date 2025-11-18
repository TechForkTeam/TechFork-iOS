import UIKit

// MARK: - Base ViewController Protocol

/// 모든 ViewController가 기본적으로 준수해야 하는 프로토콜
protocol BaseViewControllerProtocol: AnyObject {
    func setupUI()
    func setupConstraints()
    func setupActions()
}

// MARK: - Default Implementations

extension BaseViewControllerProtocol where Self: UIViewController {
    func setupActions() {
        // 기본 구현: 필요한 경우 오버라이드
    }
}
