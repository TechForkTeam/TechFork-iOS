import Foundation
import Moya

// MARK: - User API

enum UserAPI {
    case getMyInterests
    case updateMyInterests(SaveInterestsRequest)
}

extension UserAPI: TargetType {
    var baseURL: URL {
        guard let urlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: urlString) else {
            fatalError("❌ API_URL not found in Info.plist")
        }
        return url
    }
    
    var path: String {
        return "/api/v1/users/me/interests"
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
        return ["Content-Type": "application/json"]
    }
    
    var sampleData: Data {
        let response = """
        {
            "isSuccess": true,
            "code": "COMMON200",
            "message": "요청에 성공했습니다.",
            "data": {
                "interests": []
            }
        }
        """
        return response.data(using: .utf8)!
    }
}
