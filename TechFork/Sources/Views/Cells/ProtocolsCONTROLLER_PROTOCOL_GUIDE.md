# 🎮 Controller Protocol 가이드

## ✅ 생성된 프로토콜 파일

### 1. `ViewControllerProtocols.swift` - 기본 프로토콜
### 2. `SpecificViewControllerProtocols.swift` - 구체적인 VC 프로토콜

---

## 🏗️ 프로토콜 계층 구조

```
BaseViewControllerProtocol (기본)
├── setupUI()
├── setupConstraints()
└── configureContent()
    │
    ├── TableViewControllerProtocol
    │   ├── tableView
    │   ├── setupTableView()
    │   └── registerCells()
    │
    ├── CollectionViewControllerProtocol
    │   ├── collectionView
    │   ├── setupCollectionView()
    │   └── registerCells()
    │
    └── BlogDetailViewControllerProtocol
        ├── blogDetail
        ├── isBookmarked
        ├── loadWebContent()
        └── toggleBookmark()
```

---

## 📋 프로토콜 목록

### 1️⃣ `BaseViewControllerProtocol`
```swift
protocol BaseViewControllerProtocol: AnyObject {
    func setupUI()
    func setupConstraints()
    func configureContent()
}
```

**용도:** 모든 ViewController의 기본 인터페이스
**장점:** 
- 일관된 초기화 패턴
- 코드 리뷰 시 체크리스트 역할

---

### 2️⃣ `DataLoadable`
```swift
protocol DataLoadable: AnyObject {
    associatedtype DataType
    
    func loadData()
    func displayData(_ data: DataType)
    func showLoadingIndicator()
    func hideLoadingIndicator()
    func showError(_ error: Error)
}
```

**용도:** 데이터 로딩이 필요한 화면
**예시:** API 통신, DB 조회

---

### 3️⃣ `TableViewControllerProtocol`
```swift
protocol TableViewControllerProtocol: BaseViewControllerProtocol {
    var tableView: UITableView { get }
    
    func setupTableView()
    func registerCells()
}
```

**용도:** 테이블뷰를 사용하는 화면
**적용 대상:** 
- MainViewController
- BookmarkViewController
- CompanyPostsViewController

---

### 4️⃣ `CollectionViewControllerProtocol`
```swift
protocol CollectionViewControllerProtocol: BaseViewControllerProtocol {
    var collectionView: UICollectionView { get }
    
    func setupCollectionView()
    func registerCells()
}
```

**용도:** 컬렉션뷰를 사용하는 화면
**적용 대상:**
- OnboardingViewController
- InterestTagsManagementViewController

---

### 5️⃣ `Searchable`
```swift
protocol Searchable: AnyObject {
    func performSearch(query: String)
    func clearSearch()
}
```

**용도:** 검색 기능이 있는 화면
**적용 대상:**
- MainViewController
- SearchViewController

---

### 6️⃣ `Filterable`
```swift
protocol Filterable: AnyObject {
    associatedtype FilterType
    
    func applyFilter(_ filter: FilterType)
    func clearFilter()
}
```

**용도:** 필터링 기능이 있는 화면
**적용 대상:**
- MainViewController (회사별 필터)
- CompanyPostsViewController

---

### 7️⃣ `TabSelectable`
```swift
protocol TabSelectable: AnyObject {
    associatedtype TabType: RawRepresentable where TabType.RawValue == Int
    
    var currentTab: TabType { get set }
    
    func selectTab(_ tab: TabType)
    func updateTabUI(animated: Bool)
}
```

**용도:** 탭 전환 기능이 있는 화면
**적용 대상:**
- BlogDetailViewController (본문/요약 탭)

---

### 8️⃣ `AlertPresentable`
```swift
protocol AlertPresentable: AnyObject {
    func showAlert(title: String, message: String)
    func showConfirmationAlert(title: String, message: String, completion: @escaping (Bool) -> Void)
    func showActionSheet(title: String?, message: String?, actions: [UIAlertAction])
}
```

**용도:** 알림 표시 기능
**장점:** 
- Default Implementation 제공
- 일관된 알림 UI

---

## 🎯 BlogDetailViewController 적용 예시

### Before (프로토콜 없이)
```swift
class BlogDetailViewController: UIViewController {
    private enum TabType: Int {
        case content = 0
        case summary = 1
    }
    
    private let blogDetail: BlogDetail
    private var currentTab: TabType = .content
    
    private func setupUI() { }
    private func loadWebContent() { }
}
```

### After (프로토콜 적용)
```swift
class BlogDetailViewController: UIViewController, 
                                 BlogDetailViewControllerProtocol {
    
    typealias TabType = BlogDetailTabType
    
    // ✅ 프로토콜 요구사항
    let blogDetail: BlogDetail
    var currentTab: BlogDetailTabType = .content
    var isBookmarked: Bool = false
    
    // ✅ BaseViewControllerProtocol
    func setupUI() { }
    func setupConstraints() { }
    func configureContent() { }
    
    // ✅ BlogDetailViewControllerProtocol
    func loadWebContent() { }
    func toggleBookmark() { }
    
    // ✅ TabSelectable
    func selectTab(_ tab: BlogDetailTabType) { }
    func updateTabUI(animated: Bool) { }
}
```

---

## 💡 주요 개선사항

### 1. 타입 안정성
```swift
// Before: private enum으로 외부 접근 불가
private enum TabType: Int { ... }

// After: 공통 enum으로 재사용 가능
enum BlogDetailTabType: Int {
    case content = 0
    case summary = 1
}
```

### 2. 명확한 인터페이스
```swift
// ✅ 프로토콜을 보면 어떤 기능이 있는지 바로 알 수 있음
protocol BlogDetailViewControllerProtocol {
    func loadWebContent()      // 웹 로딩
    func toggleBookmark()       // 북마크
    func selectTab(_ tab: ...)  // 탭 전환
}
```

### 3. 테스트 용이성
```swift
// Mock ViewController 생성 가능
class MockBlogDetailVC: BlogDetailViewControllerProtocol {
    let blogDetail: BlogDetail
    var isBookmarked: Bool = false
    var loadWebContentCalled = false
    
    func loadWebContent() {
        loadWebContentCalled = true
    }
}
```

---

## 🧪 테스트 코드 예시

```swift
import XCTest

class BlogDetailVCTests: XCTestCase {
    var sut: MockBlogDetailViewController!
    
    func testToggleBookmark() {
        // Given
        sut = MockBlogDetailViewController(...)
        XCTAssertFalse(sut.isBookmarked)
        
        // When
        sut.toggleBookmark()
        
        // Then
        XCTAssertTrue(sut.isBookmarked)
    }
    
    func testTabSelection() {
        // Given
        sut = MockBlogDetailViewController(...)
        
        // When
        sut.selectTab(.summary)
        
        // Then
        XCTAssertEqual(sut.currentTab, .summary)
    }
}
```

---

## 📚 다른 ViewController에 적용하기

### MainViewController

```swift
class MainViewController: UIViewController, 
                          MainViewControllerProtocol,
                          Searchable,
                          Filterable {
    
    // MARK: - Properties
    var blogPosts: [BlogPost] = []
    var recommendedPosts: [BlogPost] = []
    var recentPosts: [BlogPost] = []
    
    // MARK: - TableViewControllerProtocol
    var tableView: UITableView = UITableView()
    
    func setupTableView() { }
    func registerCells() { }
    
    // MARK: - Searchable
    func performSearch(query: String) { }
    func clearSearch() { }
    
    // MARK: - Filterable
    typealias FilterType = String
    
    func applyFilter(_ filter: String) { }
    func clearFilter() { }
}
```

---

### OnboardingViewController

```swift
class OnboardingViewController: UIViewController,
                                 OnboardingViewControllerProtocol {
    
    // MARK: - Properties
    var selectedCategories: Set<String> = []
    var selectedSubcategories: Set<String> = []
    
    // MARK: - CollectionViewControllerProtocol
    var collectionView: UICollectionView = UICollectionView()
    
    func setupCollectionView() { }
    func registerCells() { }
    
    // MARK: - OnboardingViewControllerProtocol
    func completeOnboarding() { }
}
```

---

## 🎨 Design Pattern 조합

### MVVM + Protocol
```swift
// ViewModel 프로토콜
protocol BlogDetailViewModelProtocol {
    var blogDetail: BlogDetail { get }
    var isBookmarked: Bool { get set }
    
    func toggleBookmark()
    func loadWebContent()
}

// ViewController는 ViewModel에 의존
class BlogDetailViewController: UIViewController,
                                 BlogDetailViewControllerProtocol {
    
    private let viewModel: BlogDetailViewModelProtocol
    
    init(viewModel: BlogDetailViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
}
```

---

## ✅ 장점 요약

| 항목 | Before | After |
|------|--------|-------|
| **인터페이스** | 불명확 | ✅ 프로토콜로 명확 |
| **테스트** | 어려움 | ✅ Mock 쉬움 |
| **재사용** | 낮음 | ✅ 높음 |
| **타입 안정성** | 약함 | ✅ 강함 |
| **문서화** | 별도 필요 | ✅ 프로토콜이 문서 |

---

## 🚀 다음 단계

### 1단계: 다른 ViewController에 프로토콜 적용
- [ ] MainViewController
- [ ] OnboardingViewController
- [ ] MyPageViewController
- [ ] CompanyPostsViewController

### 2단계: ViewModel 프로토콜 추가 (MVVM 전환)
- [ ] BlogDetailViewModel
- [ ] MainViewModel
- [ ] OnboardingViewModel

### 3단계: 테스트 코드 작성
- [ ] Protocol 준수 여부 테스트
- [ ] Mock을 사용한 유닛 테스트

---

## 📝 체크리스트

- [x] BaseViewControllerProtocol 생성
- [x] Specific Protocol 생성
- [x] BlogDetailViewController 적용
- [x] TabType enum 분리
- [ ] 나머지 ViewController 적용
- [ ] 테스트 코드 작성

---

## 🎉 완료!

Controller Protocol이 적용되었습니다!
- ✅ 명확한 인터페이스
- ✅ 테스트 가능한 구조
- ✅ 재사용 가능한 패턴
- ✅ MVVM 전환 준비 완료

**더 체계적이고 유지보수하기 쉬운 코드가 되었습니다!** 🚀
