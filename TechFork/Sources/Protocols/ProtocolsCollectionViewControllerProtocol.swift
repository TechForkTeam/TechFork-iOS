import UIKit

// MARK: - Collection View Controller Protocol

/// 컬렉션뷰를 사용하는 ViewController 프로토콜
protocol CollectionViewControllerProtocol: BaseViewControllerProtocol {
    var collectionView: UICollectionView { get }
    
    func setupCollectionView()
    func registerCells()
    func reloadData()
}

// MARK: - Default Implementations

extension CollectionViewControllerProtocol {
    func reloadData() {
        collectionView.reloadData()
    }
}
