import Foundation

// MARK: - Filter Protocol

/// 필터 기능이 있는 ViewController 프로토콜
protocol FilterableViewControllerProtocol: AnyObject {
    associatedtype FilterType
    
    func applyFilter(_ filter: FilterType)
    func clearFilter()
}
