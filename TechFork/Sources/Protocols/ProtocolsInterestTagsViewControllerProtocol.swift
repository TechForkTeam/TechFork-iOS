import UIKit

// MARK: - Interest Tags Management ViewController Protocol

/// 관심 태그 관리 화면 프로토콜
protocol InterestTagsViewControllerProtocol: BaseViewControllerProtocol {
    var collectionView: UICollectionView { get }
    var selectedCategories: Set<String> { get set }
    var selectedSubcategories: Set<String> { get set }
    var isSelectingSubcategories: Bool { get set }
    
    func loadCurrentPreferences()
    func savePreferences()
    func updateSelectionCountLabel()
    func showAlert(title: String, message: String)
}
