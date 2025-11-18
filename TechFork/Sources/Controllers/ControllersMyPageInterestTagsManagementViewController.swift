import UIKit
import WebKit

// MARK: - Interest Tags Management View Controller

class InterestTagsManagementViewController: UIViewController, InterestTagsViewControllerProtocol, CollectionViewControllerProtocol, NavigatableViewControllerProtocol {
    
    // MARK: - Properties (InterestTagsViewControllerProtocol)
    
    var selectedCategories: Set<String> = []
    var selectedSubcategories: Set<String> = []
    var isSelectingSubcategories: Bool = false
    
    private let categories = [
        ("iOS", ["Swift", "SwiftUI", "UIKit", "Xcode"]),
        ("백엔드", ["Java", "Spring", "Node.js", "Python", "Django"]),
        ("프론트", ["React", "Vue.js", "Angular", "JavaScript", "TypeScript"]),
        ("안드로이드", ["Kotlin", "Java", "Jetpack Compose", "Android Studio"]),
        ("AI · 머신러닝", ["TensorFlow", "PyTorch", "Machine Learning", "Deep Learning"]),
        ("데브옵스", ["Docker", "Kubernetes", "AWS", "CI/CD", "Jenkins"]),
        ("클라우드", ["AWS", "Azure", "GCP", "Firebase"]),
        ("데이터사이언스", ["Python", "Pandas", "NumPy", "Jupyter", "SQL"]),
        ("보안", ["네트워크 보안", "웹 보안", "암호화", "인증"]),
        ("네트워크", ["TCP/IP", "HTTP/HTTPS", "RESTful API", "WebSocket"]),
        ("데이터베이스", ["MySQL", "PostgreSQL", "MongoDB", "Redis", "Oracle"])
    ]
    
    private var availableSubcategories: [(category: String, subcategory: String)] {
        var result: [(String, String)] = []
        for (category, subcategories) in categories {
            if selectedCategories.contains(category) {
                for subcategory in subcategories {
                    result.append((category, subcategory))
                }
            }
        }
        return result
    }
    
    // MARK: - UI Components (NavigatableViewControllerProtocol)
    
    let navigationBar: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let backButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        button.tintColor = .label
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        return button
    }()
    
    let navigationTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "관심 태그 관리"
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let headerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "관심 분야를 선택해주세요"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "이 정보를 바탕으로 맞춤형 게시글을 추천해드려요!"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let selectionCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .systemPurple
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let collectionView: UICollectionView = {
        let layout = LeftAlignedCollectionViewFlowLayout()
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    private let buttonContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var nextButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("다음으로", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("저장", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isHidden = true
        button.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        loadCurrentPreferences()
        updateSelectionCountLabel()
    }
    
    // MARK: - Setup
    
    func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(navigationBar)
        navigationBar.addSubview(backButton)
        navigationBar.addSubview(navigationTitleLabel)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(headerContainerView)
        headerContainerView.addSubview(titleLabel)
        headerContainerView.addSubview(subtitleLabel)
        headerContainerView.addSubview(selectionCountLabel)
        headerContainerView.addSubview(collectionView)
        
        view.addSubview(buttonContainerView)
        buttonContainerView.addSubview(dividerView)
        buttonContainerView.addSubview(nextButton)
        buttonContainerView.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            // Navigation Bar
            navigationBar.topAnchor.constraint(equalTo: view.topAnchor),
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 44),
            
            backButton.leadingAnchor.constraint(equalTo: navigationBar.leadingAnchor, constant: 8),
            backButton.bottomAnchor.constraint(equalTo: navigationBar.bottomAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            
            navigationTitleLabel.centerXAnchor.constraint(equalTo: navigationBar.centerXAnchor),
            navigationTitleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            
            // Scroll View
            scrollView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: buttonContainerView.topAnchor),
            
            // Content View
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Header Container
            headerContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            headerContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            headerContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            headerContainerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 400),
            
            titleLabel.topAnchor.constraint(equalTo: headerContainerView.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            selectionCountLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 12),
            selectionCountLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            
            collectionView.topAnchor.constraint(equalTo: selectionCountLabel.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 20),
            collectionView.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -20),
            collectionView.bottomAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: -24),
            collectionView.heightAnchor.constraint(greaterThanOrEqualToConstant: 300),
            
            // Button Container
            buttonContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            buttonContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            buttonContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            buttonContainerView.heightAnchor.constraint(equalToConstant: 100),
            
            dividerView.topAnchor.constraint(equalTo: buttonContainerView.topAnchor),
            dividerView.leadingAnchor.constraint(equalTo: buttonContainerView.leadingAnchor),
            dividerView.trailingAnchor.constraint(equalTo: buttonContainerView.trailingAnchor),
            dividerView.heightAnchor.constraint(equalToConstant: 0.5),
            
            nextButton.topAnchor.constraint(equalTo: buttonContainerView.topAnchor, constant: 16),
            nextButton.leadingAnchor.constraint(equalTo: buttonContainerView.leadingAnchor, constant: 40),
            nextButton.trailingAnchor.constraint(equalTo: buttonContainerView.trailingAnchor, constant: -40),
            nextButton.heightAnchor.constraint(equalToConstant: 56),
            
            saveButton.topAnchor.constraint(equalTo: buttonContainerView.topAnchor, constant: 16),
            saveButton.leadingAnchor.constraint(equalTo: buttonContainerView.leadingAnchor, constant: 40),
            saveButton.trailingAnchor.constraint(equalTo: buttonContainerView.trailingAnchor, constant: -40),
            saveButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
    }
    
    func registerCells() {
        collectionView.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
    }
    
    func reloadData() {
        collectionView.reloadData()
    }
    
    func setupConstraints() {
        // Constraints are already set up in setupUI()
    }
    
    func setupActions() {
        // Actions are already configured in button initialization
    }
    
    func setupNavigationBar() {
        // Navigation bar is already set up in setupUI()
    }
    
    // MARK: - Data Loading
    
    func loadCurrentPreferences() {
        // TODO: 저장된 사용자 설정 불러오기
        // 임시로 일부 카테고리를 선택된 상태로 설정
        selectedCategories = ["iOS", "백엔드"]
        selectedSubcategories = ["Swift", "SwiftUI", "Java", "Spring"]
    }
    
    // MARK: - Actions
    
    func updateSelectionCountLabel() {
        if isSelectingSubcategories {
            selectionCountLabel.text = "선택된 세부 키워드: \(selectedSubcategories.count)개"
        } else {
            selectionCountLabel.text = "선택된 분야: \(selectedCategories.count)개"
        }
    }
    
    @objc func backButtonTapped() {
        if isSelectingSubcategories {
            // 소분류에서 대분류로 돌아가기
            isSelectingSubcategories = false
            titleLabel.text = "관심 분야를 선택해주세요"
            subtitleLabel.text = "이 정보를 바탕으로 맞춤형 게시글을 추천해드려요!"
            nextButton.isHidden = false
            saveButton.isHidden = true
            collectionView.reloadData()
            updateSelectionCountLabel()
            
            // 햅틱 피드백
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        } else {
            // 이전 화면으로
            dismiss(animated: true)
        }
    }
    
    @objc private func nextButtonTapped() {
        if selectedCategories.isEmpty {
            showAlert(title: "분야 선택", message: "최소 1개 이상의 관심 분야를 선택해주세요.")
            return
        }
        
        // 소분류 선택 단계로 이동
        isSelectingSubcategories = true
        titleLabel.text = "세부 키워드를 선택해주세요"
        subtitleLabel.text = "선택한 분야의 세부 기술 스택을 골라주세요!"
        nextButton.isHidden = true
        saveButton.isHidden = false
        collectionView.reloadData()
        updateSelectionCountLabel()
        
        // 햅틱 피드백
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    @objc private func saveButtonTapped() {
        if selectedSubcategories.isEmpty {
            showAlert(title: "세부 분야 선택", message: "최소 1개 이상의 세부 키워드를 선택해주세요.")
            return
        }
        
        // 선택 사항 저장
        savePreferences()
        
        // 햅틱 피드백
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // 완료 알림 표시
        showSuccessAlert()
    }
    
    func savePreferences() {
        // TODO: UserDefaults 또는 서버에 저장
        print("저장된 분야: \(selectedCategories)")
        print("저장된 세부 분야: \(selectedSubcategories)")
    }
    
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAlert() {
        let alert = UIAlertController(title: "저장 완료", message: "관심 태그가 성공적으로 저장되었습니다.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default) { [weak self] _ in
            self?.dismiss(animated: true)
        })
        present(alert, animated: true)
    }
}

// MARK: - UICollectionView DataSource & Delegate

extension InterestTagsManagementViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isSelectingSubcategories {
            return availableSubcategories.count
        } else {
            return categories.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as? CategoryCell else {
            return UICollectionViewCell()
        }
        
        if isSelectingSubcategories {
            // 소분류 표시
            let item = availableSubcategories[indexPath.item]
            let isSelected = selectedSubcategories.contains(item.subcategory)
            cell.configure(with: item.subcategory, isSelected: isSelected, showCategory: true, categoryName: item.category)
        } else {
            // 대분류 표시
            let (category, _) = categories[indexPath.item]
            let isSelected = selectedCategories.contains(category)
            cell.configure(with: category, isSelected: isSelected)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if isSelectingSubcategories {
            // 소분류 선택/해제
            let item = availableSubcategories[indexPath.item]
            if selectedSubcategories.contains(item.subcategory) {
                selectedSubcategories.remove(item.subcategory)
            } else {
                selectedSubcategories.insert(item.subcategory)
            }
            collectionView.reloadItems(at: [indexPath])
            updateSelectionCountLabel()
        } else {
            // 대분류 선택/해제
            let (category, subcategories) = categories[indexPath.item]
            if selectedCategories.contains(category) {
                selectedCategories.remove(category)
                
                // 대분류 해제 시 해당 소분류도 모두 해제
                selectedSubcategories = selectedSubcategories.filter { !subcategories.contains($0) }
            } else {
                selectedCategories.insert(category)
            }
            collectionView.reloadItems(at: [indexPath])
            updateSelectionCountLabel()
        }
        
        // 햅틱 피드백
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct InterestTagsManagementViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            InterestTagsManagementViewControllerRepresentable()
                .previewDisplayName("관심 태그 관리")
            
            InterestTagsManagementViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("관심 태그 관리 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct InterestTagsManagementViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let viewController = InterestTagsManagementViewController()
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.navigationBar.isHidden = true
        return navigationController
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed
    }
}
#endif
