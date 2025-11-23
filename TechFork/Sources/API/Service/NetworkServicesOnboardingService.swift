import Foundation
import RxSwift
import Moya

// MARK: - Onboarding Service Protocol

protocol OnboardingServiceProtocol {
    func getInterests() -> Single<[InterestCategory]>
    func saveInterests(_ interests: [UserInterest]) -> Single<Void>
}

// MARK: - Onboarding Service

final class OnboardingService<Provider: NetworkProviderProtocol>: OnboardingServiceProtocol where Provider.Target == OnboardingAPI {
    
    private let provider: Provider
    
    init(provider: Provider) {
        self.provider = provider
    }
    
    func getInterests() -> Single<[InterestCategory]> {
        return provider.request(.getInterests)
            .map(BaseResponse<InterestCategoriesResponse>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data.categories
            }
    }
    
    func saveInterests(_ interests: [UserInterest]) -> Single<Void> {
        let request = SaveInterestsRequest(interests: interests)
        return provider.request(.saveInterests(request))
            .map(BaseResponse<EmptyResponse>.self)
            .map { response in
                guard response.isSuccess else {
                    throw NetworkError.serverError(response.message)
                }
                return ()
            }
    }
}

extension OnboardingService where Provider == NetworkProvider<OnboardingAPI> {
    convenience init() {
        self.init(provider: NetworkProvider<OnboardingAPI>())
    }
}
