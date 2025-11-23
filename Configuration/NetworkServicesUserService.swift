import Foundation
import Moya
import RxSwift

// MARK: - User Service Protocol

protocol UserServiceProtocol {
    func getMyInterests() -> Single<[InterestItemDTO]>
    func updateMyInterests(_ request: SaveInterestsRequest) -> Single<Void>
}

// MARK: - User Service

final class UserService: UserServiceProtocol {
    
    private let provider: MoyaProvider<UserAPI>
    
    init(provider: MoyaProvider<UserAPI> = MoyaProvider<UserAPI>(plugins: [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))])) {
        self.provider = provider
    }
    
    func getMyInterests() -> Single<[InterestItemDTO]> {
        return provider.rx.request(.getMyInterests)
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<UserInterestsResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data.interests)
            }
    }
    
    func updateMyInterests(_ request: SaveInterestsRequest) -> Single<Void> {
        return provider.rx.request(.updateMyInterests(request))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<EmptyData>.self)
            .flatMap { response in
                guard response.isSuccess else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(())
            }
    }
}
