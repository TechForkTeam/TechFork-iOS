import Foundation
import Moya
import RxSwift

// MARK: - Onboarding Service Protocol

protocol OnboardingServiceProtocol {
    func getInterests() -> Single<InterestCategoriesResponse>
    func saveInterests(_ request: SaveInterestsRequest) -> Single<Void>
}

// MARK: - Onboarding Service

final class OnboardingService: OnboardingServiceProtocol {
    
    private let provider: MoyaProvider<OnboardingAPI>
    
    init(provider: MoyaProvider<OnboardingAPI> = MoyaProvider<OnboardingAPI>(plugins: [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))])) {
        self.provider = provider
    }
    
    func getInterests() -> Single<InterestCategoriesResponse> {
        return provider.rx.request(.getInterests)
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<InterestCategoriesResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data)
            }
    }
    
    func saveInterests(_ request: SaveInterestsRequest) -> Single<Void> {
        return provider.rx.request(.saveInterests(request))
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
