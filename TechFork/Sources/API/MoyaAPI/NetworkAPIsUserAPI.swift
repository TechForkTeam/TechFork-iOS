import Foundation
import Moya

// MARK: - User API

enum UserAPI {
    case getMyInterests
    case updateMyInterests(SaveInterestsRequest)
}

extension UserAPI: TargetType {
    var baseURL: URL {
        guard let baseUrlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: baseUrlString) else {
            fatalError("❌ API_URL not found or invalid in Info.plist")
        }
        return url
    }
    
    var path: String {
        switch self {
        case .getMyInterests, .updateMyInterests:
            return "/api/v1/users/me/interests"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getMyInterests:
            return .get
        case .updateMyInterests:
            return .put
        }
    }
    
    var task: Moya.Task {
        switch self {
        case .getMyInterests:
            return .requestPlain
        case .updateMyInterests(let request):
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
