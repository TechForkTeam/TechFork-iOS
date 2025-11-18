import UIKit

// MARK: - Empty State Protocol

/// 빈 상태를 표시하는 ViewController 프로토콜
protocol EmptyStateViewControllerProtocol: AnyObject {
    var emptyStateView: UIView { get }
    var emptyIconView: UIImageView { get }
    var emptyStateLabel: UILabel { get }
    
    func showEmptyState()
    func hideEmptyState()
}

// MARK: - Default Implementations

extension EmptyStateViewControllerProtocol {
    func showEmptyState() {
        emptyStateView.isHidden = false
    }
    
    func hideEmptyState() {
        emptyStateView.isHidden = true
    }
}
