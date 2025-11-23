import Foundation
import RxSwift
import Moya

// MARK: - User Service Protocol

protocol UserServiceProtocol {
    func getMyInterests() -> Single<[UserInterest]>
    func updateMyInterests(_ interests: [UserInterest]) -> Single<Void>
}

// MARK: - User Service

final class UserService<Provider: NetworkProviderProtocol>: UserServiceProtocol where Provider.Target == UserAPI {
    
    private let provider: Provider
    
    init(provider: Provider) {
        self.provider = provider
    }
    
    func getMyInterests() -> Single<[UserInterest]> {
        return provider.request(.getMyInterests)
            .map(BaseResponse<UserInterestsResponse>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data.interests
            }
    }
    
    func updateMyInterests(_ interests: [UserInterest]) -> Single<Void> {
        let request = SaveInterestsRequest(interests: interests)
        return provider.request(.updateMyInterests(request))
            .map(BaseResponse<EmptyResponse>.self)
            .map { response in
                guard response.isSuccess else {
                    throw NetworkError.serverError(response.message)
                }
                return ()
            }
    }
}

extension UserService where Provider == NetworkProvider<UserAPI> {
    convenience init() {
        self.init(provider: NetworkProvider<UserAPI>())
    }
}
