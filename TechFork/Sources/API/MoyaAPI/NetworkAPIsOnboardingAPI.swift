import Foundation
import Moya

// MARK: - Onboarding API

enum OnboardingAPI {
    case getInterests
    case saveInterests(SaveInterestsRequest)
}

extension OnboardingAPI: TargetType {
    var baseURL: URL {
        guard let baseUrlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: baseUrlString) else {
            fatalError("❌ API_URL not found or invalid in Info.plist")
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
        return [
            "Content-Type": "application/json",
            "Accept": "*/*"
        ]
    }
}
