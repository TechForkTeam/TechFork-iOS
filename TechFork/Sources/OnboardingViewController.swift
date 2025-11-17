import UIKit

import UIKit

// MARK: - Category Model

struct Category {
    let id: String
    let name: String
    let subcategories: [String]
}

// MARK: - Onboarding View Controller

class OnboardingViewController: UIViewController {
    
    // MARK: - Properties
    
    private let categories: [Category] = [
        Category(id: "ios", name: "iOS", subcategories: ["Swift", "SwiftUI", "UIKit", "Xcode"]),
        Category(id: "backend", name: "백엔드", subcategories: ["Java", "Spring", "Node.js", "Python", "Django"]),
        Category(id: "frontend", name: "프론트", subcategories: ["React", "Vue.js", "Angular", "JavaScript", "TypeScript"]),
        Category(id: "android", name: "안드로이드", subcategories: ["Kotlin", "Java", "Jetpack Compose", "Android Studio"]),
        Category(id: "ai", name: "AI · 머신러닝", subcategories: ["TensorFlow", "PyTorch", "Machine Learning", "Deep Learning"]),
        Category(id: "devops", name: "데브옵스", subcategories: ["Docker", "Kubernetes", "AWS", "CI/CD", "Jenkins"]),
        Category(id: "cloud", name: "클라우드", subcategories: ["AWS", "Azure", "GCP", "Firebase"]),
        Category(id: "datascience", name: "데이터사이언스", subcategories: ["Python", "Pandas", "NumPy", "Jupyter", "SQL"]),
        Category(id: "security", name: "보안", subcategories: ["네트워크 보안", "웹 보안", "암호화", "인증"]),
        Category(id: "system", name: "시스템/운영체제", subcategories: ["Linux", "Unix", "Windows Server", "시스템 프로그래밍"]),
        Category(id: "network", name: "네트워크", subcategories: ["TCP/IP", "HTTP/HTTPS", "RESTful API", "WebSocket"]),
        Category(id: "database", name: "데이터베이스", subcategories: ["MySQL", "PostgreSQL", "MongoDB", "Redis", "Oracle"]),
        Category(id: "game", name: "게임개발", subcategories: ["Unity", "Unreal Engine", "C#", "C++"]),
        Category(id: "embedded", name: "임베디드", subcategories: ["C", "C++", "Arduino", "Raspberry Pi", "RTOS"]),
        Category(id: "arvr", name: "AR/VR/XR", subcategories: ["ARKit", "RealityKit", "Unity AR", "VR Development"]),
        Category(id: "ux", name: "UX/IT", subcategories: ["Figma", "Sketch", "Adobe XD", "프로토타이핑"]),
        Category(id: "blockchain", name: "재능", subcategories: ["이더리움", "스마트 컨트랙트", "Solidity", "Web3"]),
        Category(id: "web3", name: "블록체인/Web3", subcategories: ["블록체인 기초", "DApp", "NFT", "암호화폐"])
    ]
    
    private var selectedCategories: Set<String> = [] // 선택된 대분류 ID들
    private var selectedSubcategories: Set<String> = []
    private var isSelectingSubcategories: Bool = false // 소분류 선택 모드인지
    
    private var currentProgress: Float = 0.33 {
        didSet {
            progressView.setProgress(currentProgress, animated: true)
            progressLabel.text = "\(Int(currentProgress * 100))% 작성 완료"
        }
    }
    
    // 선택된 대분류들의 모든 소분류를 가져오기
    private var availableSubcategories: [(category: String, subcategory: String)] {
        var result: [(String, String)] = []
        for categoryId in selectedCategories {
            if let category = categories.first(where: { $0.id == categoryId }) {
                for subcategory in category.subcategories {
                    result.append((category.name, subcategory))
                }
            }
        }
        return result
    }
    
    // MARK: - UI Components
    
    private let backButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        button.tintColor = .label
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let progressLabel: UILabel = {
        let label = UILabel()
        label.text = "33% 작성 완료"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let progressView: UIProgressView = {
        let progress = UIProgressView(progressViewStyle: .default)
        progress.progress = 0.33
        progress.progressTintColor = .systemPurple
        progress.trackTintColor = .systemGray5
        progress.translatesAutoresizingMaskIntoConstraints = false
        return progress
    }()
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "내 선호 분야를 선택해주세요"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "이 정보를 바탕으로 게시글을 추천해줘요!"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let categoryCollectionView: UICollectionView = {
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
    
    private let nextButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("다음으로", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let selectionCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .systemPurple
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(backButton)
        view.addSubview(progressLabel)
        view.addSubview(progressView)
        view.addSubview(containerView)
        view.addSubview(nextButton)
        
        containerView.addSubview(titleLabel)
        containerView.addSubview(subtitleLabel)
        containerView.addSubview(selectionCountLabel)
        containerView.addSubview(categoryCollectionView)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            
            progressLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            progressLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            progressView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 16),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            progressView.heightAnchor.constraint(equalToConstant: 4),
            
            containerView.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 24),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -16),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            
            selectionCountLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            selectionCountLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            selectionCountLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            categoryCollectionView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            categoryCollectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            categoryCollectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            categoryCollectionView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -24),
            
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            nextButton.heightAnchor.constraint(equalToConstant: 56)
        ])
        
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
        
        updateSelectionCountLabel()
    }
    
    private func setupCollectionView() {
        categoryCollectionView.delegate = self
        categoryCollectionView.dataSource = self
        categoryCollectionView.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
    }
    
    // MARK: - Actions
    
    private func updateSelectionCountLabel() {
        if isSelectingSubcategories {
            selectionCountLabel.isHidden = false
            selectionCountLabel.text = "\(selectedSubcategories.count)개 선택됨"
        } else {
            selectionCountLabel.isHidden = false
            selectionCountLabel.text = "\(selectedCategories.count)개 선택됨"
        }
    }
    
    @objc private func backButtonTapped() {
        if isSelectingSubcategories {
            // 소분류에서 대분류로 돌아가기
            isSelectingSubcategories = false
            currentProgress = 0.33
            titleLabel.text = "내 선호 분야를 선택해주세요"
            subtitleLabel.text = "이 정보를 바탕으로 게시글을 추천해줘요!"
            nextButton.setTitle("다음으로", for: .normal)
            categoryCollectionView.reloadData()
            updateSelectionCountLabel()
        } else {
            // 이전 화면으로
            navigationController?.popViewController(animated: true)
        }
    }
    
    @objc private func nextButtonTapped() {
        if !isSelectingSubcategories {
            // 대분류 선택 단계
            if selectedCategories.isEmpty {
                let alert = UIAlertController(title: "분야 선택", message: "관심 분야를 선택해주세요.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "확인", style: .default))
                present(alert, animated: true)
            } else {
                // 소분류 선택 단계로 이동
                isSelectingSubcategories = true
                currentProgress = 0.66
                titleLabel.text = "세부 키워드를 선택해주세요"
                subtitleLabel.text = "선택한 분야의 세부 기술 스택을 골라주세요!"
                nextButton.setTitle("완료", for: .normal)
                categoryCollectionView.reloadData()
                updateSelectionCountLabel()
                
                // 햅틱 피드백
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
            }
        } else {
            // 소분류 선택 단계
            if selectedSubcategories.isEmpty {
                let alert = UIAlertController(title: "세부 분야 선택", message: "관심 있는 세부 분야를 선택해주세요.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "확인", style: .default))
                present(alert, animated: true)
            } else {
                // 선택 완료
                let categoryNames = selectedCategories.compactMap { id in
                    categories.first(where: { $0.id == id })?.name
                }
                print("선택된 분야: \(categoryNames)")
                print("선택된 세부 분야: \(selectedSubcategories)")
                
                // 햅틱 피드백
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                
                // 다음 화면으로 이동 (여기서는 메인 탭바로 이동)
                let tabBarController = MainTabBarController()
                if let windowScene = view.window?.windowScene,
                   let window = windowScene.windows.first {
                    window.rootViewController = tabBarController
                    UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
                }
            }
        }
    }
}

// MARK: - UICollectionView DataSource & Delegate

extension OnboardingViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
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
            let category = categories[indexPath.item]
            let isSelected = selectedCategories.contains(category.id)
            cell.configure(with: category.name, isSelected: isSelected)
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
            let category = categories[indexPath.item]
            if selectedCategories.contains(category.id) {
                selectedCategories.remove(category.id)
            } else {
                selectedCategories.insert(category.id)
            }
            collectionView.reloadItems(at: [indexPath])
            updateSelectionCountLabel()
        }
        
        // 햅틱 피드백
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}

// MARK: - Category Cell

class CategoryCell: UICollectionViewCell {
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let categoryBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10, weight: .semibold)
        label.textAlignment = .center
        label.textColor = .systemPurple
        label.backgroundColor = .systemPurple.withAlphaComponent(0.1)
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(stackView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(categoryBadgeLabel)
        
        contentView.layer.cornerRadius = 20
        contentView.layer.borderWidth = 1.5
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            
            categoryBadgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 32),
            categoryBadgeLabel.heightAnchor.constraint(equalToConstant: 16)
        ])
    }
    
    func configure(with title: String, isSelected: Bool, showCategory: Bool = false, categoryName: String? = nil) {
        titleLabel.text = title
        
        // 카테고리 배지 표시
        if showCategory, let categoryName = categoryName {
            categoryBadgeLabel.isHidden = false
            categoryBadgeLabel.text = categoryName
        } else {
            categoryBadgeLabel.isHidden = true
        }
        
        if isSelected {
            contentView.backgroundColor = .systemPurple.withAlphaComponent(0.15)
            contentView.layer.borderColor = UIColor.systemPurple.cgColor
            titleLabel.textColor = .systemPurple
        } else {
            contentView.backgroundColor = .systemBackground
            contentView.layer.borderColor = UIColor.systemGray4.cgColor
            titleLabel.textColor = .label
        }
    }
}

// MARK: - Left Aligned Collection View Flow Layout

class LeftAlignedCollectionViewFlowLayout: UICollectionViewFlowLayout {
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let attributes = super.layoutAttributesForElements(in: rect) else {
            return nil
        }
        
        var leftMargin = sectionInset.left
        var maxY: CGFloat = -1.0
        
        let modifiedAttributes = attributes.map { $0.copy() as! UICollectionViewLayoutAttributes }
        
        for attribute in modifiedAttributes {
            if attribute.frame.origin.y >= maxY {
                leftMargin = sectionInset.left
            }
            
            attribute.frame.origin.x = leftMargin
            
            leftMargin += attribute.frame.width + minimumInteritemSpacing
            maxY = max(attribute.frame.maxY, maxY)
        }
        
        return modifiedAttributes
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct OnboardingViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            OnboardingViewControllerRepresentable()
                .previewDisplayName("온보딩")
            
            OnboardingViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("온보딩 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct OnboardingViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> OnboardingViewController {
        return OnboardingViewController()
    }
    
    func updateUIViewController(_ uiViewController: OnboardingViewController, context: Context) {
        // No updates needed
    }
}
#endif
