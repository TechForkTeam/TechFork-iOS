import UIKit
import AuthenticationServices

class LoginViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .label
        imageView.image = UIImage(systemName: "doc.text.fill")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "TechFork"
        label.font = .systemFont(ofSize: 36, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "개발 블로그를 한 곳에서"
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var appleSignInButton: ASAuthorizationAppleIDButton = {
        let button = ASAuthorizationAppleIDButton(
            authorizationButtonType: .signIn,
            authorizationButtonStyle: traitCollection.userInterfaceStyle == .dark ? .white : .black
        )
        button.addTarget(self, action: #selector(handleAppleSignIn), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let featuresStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupFeatures()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        
        // 다크모드 변경 시 버튼 스타일 업데이트
        if traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            updateAppleSignInButton()
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(logoImageView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(featuresStackView)
        view.addSubview(appleSignInButton)
        
        NSLayoutConstraint.activate([
            // Logo
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            logoImageView.widthAnchor.constraint(equalToConstant: 80),
            logoImageView.heightAnchor.constraint(equalToConstant: 80),
            
            // Title
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 24),
            
            // Subtitle
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            
            // Features
            featuresStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            featuresStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            featuresStackView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 60),
            
            // Apple Sign In Button
            appleSignInButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            appleSignInButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            appleSignInButton.widthAnchor.constraint(equalToConstant: 280),
            appleSignInButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupFeatures() {
        let features = [
            ("bookmark.fill", "다양한 테크 블로그 구독"),
            ("bell.fill", "새 글 알림"),
            ("heart.fill", "좋아하는 글 저장")
        ]
        
        features.forEach { iconName, text in
            let featureView = createFeatureView(iconName: iconName, text: text)
            featuresStackView.addArrangedSubview(featureView)
        }
    }
    
    private func createFeatureView(iconName: String, text: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImageView = UIImageView()
        iconImageView.image = UIImage(systemName: iconName)
        iconImageView.tintColor = .systemBlue
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(iconImageView)
        container.addSubview(label)
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            label.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            label.topAnchor.constraint(equalTo: container.topAnchor),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        
        return container
    }
    
    private func updateAppleSignInButton() {
        // 기존 버튼 제거
        appleSignInButton.removeFromSuperview()
        
        // 새 버튼 생성
        let newButton = ASAuthorizationAppleIDButton(
            authorizationButtonType: .signIn,
            authorizationButtonStyle: traitCollection.userInterfaceStyle == .dark ? .white : .black
        )
        newButton.addTarget(self, action: #selector(handleAppleSignIn), for: .touchUpInside)
        newButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(newButton)
        
        NSLayoutConstraint.activate([
            newButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            newButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            newButton.widthAnchor.constraint(equalToConstant: 280),
            newButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        appleSignInButton = newButton
    }
    
    // MARK: - Actions
    
    @objc private func handleAppleSignIn() {
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
}

// MARK: - ASAuthorizationControllerDelegate

extension LoginViewController: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        switch authorization.credential {
        case let appleIDCredential as ASAuthorizationAppleIDCredential:
            let userIdentifier = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let email = appleIDCredential.email
            
            // 로그인 성공 처리
            print("Apple Sign In 성공")
            print("User ID: \(userIdentifier)")
            print("Full Name: \(fullName?.formatted() ?? "N/A")")
            print("Email: \(email ?? "N/A")")
            
            // TODO: 서버에 인증 정보 전송 및 메인 화면으로 전환
            handleSuccessfulLogin()
            
        default:
            break
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        // 로그인 실패 처리
        print("Apple Sign In 실패: \(error.localizedDescription)")
        
        let alert = UIAlertController(
            title: "로그인 실패",
            message: "Apple 로그인에 실패했습니다. 다시 시도해주세요.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    private func handleSuccessfulLogin() {
        // 메인 화면으로 전환하는 로직
        // 예: SceneDelegate나 AppDelegate에서 rootViewController 변경
        
        let alert = UIAlertController(
            title: "로그인 성공",
            message: "TechFork에 오신 것을 환영합니다!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "확인", style: .default) { [weak self] _ in
            // TODO: 메인 화면으로 전환
            // 예시:
            // let mainVC = MainTabBarController()
            // self?.view.window?.rootViewController = mainVC
        })
        present(alert, animated: true)
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding

extension LoginViewController: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return view.window!
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct LoginViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            LoginViewControllerRepresentable()
                .previewDisplayName("로그인 화면")
            
            LoginViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("로그인 화면 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct LoginViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> LoginViewController {
        return LoginViewController()
    }
    
    func updateUIViewController(_ uiViewController: LoginViewController, context: Context) {
        // No updates needed
    }
}
#endif
