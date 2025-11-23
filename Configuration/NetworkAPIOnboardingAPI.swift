import Foundation
import Moya

// MARK: - Onboarding API

enum OnboardingAPI {
    case getInterests
    case saveInterests(SaveInterestsRequest)
}

extension OnboardingAPI: TargetType {
    var baseURL: URL {
        guard let urlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: urlString) else {
            fatalError("❌ API_URL not found in Info.plist")
        }
        return url
    }
    
    var path: String {
        switch self {
        case .getInterests, .saveInterests:
            return "/api/v1/onboarding/interests"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getInterests:
            return .get
        case .saveInterests:
            return .post
        }
    }
    
    var task: Moya.Task {
        switch self {
        case .getInterests:
            return .requestPlain
        case .saveInterests(let request):
            return .requestJSONEncodable(request)
        }
    }
    
    var headers: [String: String]? {
        return ["Content-Type": "application/json"]
    }
    
    var sampleData: Data {
        switch self {
        case .getInterests:
            let response = """
            {
                "isSuccess": true,
                "code": "COMMON200",
                "message": "요청에 성공했습니다.",
                "data": {
                    "categories": [
                        {
                            "category": "IOS",
                            "displayName": "iOS",
                            "keywords": [
                                {"keyword": "SWIFT", "displayName": "Swift"},
                                {"keyword": "SWIFTUI", "displayName": "SwiftUI"}
                            ]
                        }
                    ]
                }
            }
            """
            return response.data(using: .utf8)!
        case .saveInterests:
            let response = """
            {
                "isSuccess": true,
                "code": "COMMON201",
                "message": "요청이 성공적으로 처리되어 리소스가 생성되었습니다."
            }
            """
            return response.data(using: .utf8)!
        }
    }
}
