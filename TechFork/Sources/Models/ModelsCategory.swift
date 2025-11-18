import Foundation

// MARK: - Category Model

struct Category {
    let id: String
    let name: String
    let subcategories: [String]
}

// MARK: - Category Extensions

extension Category {
    static let allCategories: [Category] = [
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
        Category(id: "web3", name: "블록체인/Web3", subcategories: ["블록체인 기초", "DApp", "NFT", "암호화폐","이더리움", "스마트 컨트랙트", "Solidity", "Web3"])
    ]
}
