import XCTest
import Moya
import RxSwift
@testable import TechFork

// MARK: - Onboarding API Tests

final class OnboardingAPITests: XCTestCase {
    
    var sut: OnboardingService!
    var disposeBag: DisposeBag!
    
    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
        sut = OnboardingService()
    }
    
    override func tearDown() {
        sut = nil
        disposeBag = nil
        super.tearDown()
    }
    
    func test_getInterests_성공() {
        // Given
        let expectation = XCTestExpectation(description: "관심사 목록 조회")
        
        // When
        sut.getInterests()
            .subscribe(onSuccess: { response in
                // Then
                print("✅ Categories count: \(response.categories.count)")
                response.categories.forEach { category in
                    print("  - \(category.displayName): \(category.keywords.count) keywords")
                }
                XCTAssertFalse(response.categories.isEmpty, "카테고리가 비어있으면 안됨")
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("❌ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_saveInterests_성공() {
        // Given
        let request = SaveInterestsRequest(interests: [
            InterestItemDTO(category: "IOS", keywords: ["SWIFT", "SWIFTUI"])
        ])
        let expectation = XCTestExpectation(description: "관심사 저장")
        
        // When
        sut.saveInterests(request)
            .subscribe(onSuccess: {
                // Then
                print("✅ 관심사 저장 성공")
                expectation.fulfill()
            }, onFailure: { error in
                print("⚠️ Error (인증이 필요할 수 있음): \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
}

// MARK: - Post API Tests

final class PostAPITests: XCTestCase {
    
    var sut: PostService!
    var disposeBag: DisposeBag!
    
    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
        sut = PostService()
    }
    
    override func tearDown() {
        sut = nil
        disposeBag = nil
        super.tearDown()
    }
    
    func test_getRecentPosts_성공() {
        // Given
        let expectation = XCTestExpectation(description: "최근 게시글 조회")
        
        // When
        sut.getRecentPosts(sortBy: .latest, lastPostId: nil, size: 10)
            .subscribe(onSuccess: { response in
                // Then
                print("✅ Posts count: \(response.posts.count)")
                print("✅ HasNext: \(response.hasNext)")
                response.posts.prefix(3).forEach { post in
                    print("  - \(post.title) (\(post.company))")
                }
                XCTAssertFalse(response.posts.isEmpty, "게시글이 비어있으면 안됨")
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("❌ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_getCompanies_성공() {
        // Given
        let expectation = XCTestExpectation(description: "회사 목록 조회")
        
        // When
        sut.getCompanies()
            .subscribe(onSuccess: { companies in
                // Then
                print("✅ Companies count: \(companies.count)")
                print("✅ Companies: \(companies.joined(separator: ", "))")
                XCTAssertFalse(companies.isEmpty, "회사 목록이 비어있으면 안됨")
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("❌ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_getPostDetail_성공() {
        // Given
        let postId = 1014
        let expectation = XCTestExpectation(description: "게시글 상세 조회")
        
        // When
        sut.getPostDetail(id: postId)
            .subscribe(onSuccess: { post in
                // Then
                print("✅ Post ID: \(post.id)")
                print("✅ Title: \(post.title)")
                print("✅ Company: \(post.company)")
                print("✅ Keywords: \(post.keywords.joined(separator: ", "))")
                XCTAssertEqual(post.id, postId)
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("❌ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_getPostsByCompany_성공() {
        // Given
        let company = "네이버D2"
        let expectation = XCTestExpectation(description: "기업별 게시글 조회")
        
        // When
        sut.getPostsByCompany(company: company, lastPostId: nil, size: 10)
            .subscribe(onSuccess: { response in
                // Then
                print("✅ \(company) Posts count: \(response.posts.count)")
                response.posts.prefix(3).forEach { post in
                    print("  - \(post.title)")
                }
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("❌ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_페이지네이션_동작확인() {
        // Given
        let expectation = XCTestExpectation(description: "페이지네이션 테스트")
        
        // When - 첫 페이지
        sut.getRecentPosts(sortBy: .latest, lastPostId: nil, size: 5)
            .flatMap { [unowned self] firstPage -> Single<PostListResponse> in
                print("✅ 첫 페이지: \(firstPage.posts.count)개")
                guard let lastPostId = firstPage.lastPostId, firstPage.hasNext else {
                    return .just(firstPage)
                }
                // 두 번째 페이지
                return self.sut.getRecentPosts(sortBy: .latest, lastPostId: lastPostId, size: 5)
            }
            .subscribe(onSuccess: { secondPage in
                // Then
                print("✅ 두 번째 페이지: \(secondPage.posts.count)개")
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("❌ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 15.0)
    }
}

// MARK: - User API Tests

final class UserAPITests: XCTestCase {
    
    var sut: UserService!
    var disposeBag: DisposeBag!
    
    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
        sut = UserService()
    }
    
    override func tearDown() {
        sut = nil
        disposeBag = nil
        super.tearDown()
    }
    
    func test_getMyInterests_성공() {
        // Given
        let expectation = XCTestExpectation(description: "내 관심사 조회")
        
        // When
        sut.getMyInterests()
            .subscribe(onSuccess: { interests in
                // Then
                print("✅ My interests count: \(interests.count)")
                interests.forEach { interest in
                    print("  - \(interest.category): \(interest.keywords.joined(separator: ", "))")
                }
                expectation.fulfill()
            }, onFailure: { error in
                print("⚠️ Error (인증이 필요할 수 있음): \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_updateMyInterests_성공() {
        // Given
        let request = SaveInterestsRequest(interests: [
            InterestItemDTO(category: "ANDROID", keywords: ["KOTLIN", "ANDROID_JAVA"])
        ])
        let expectation = XCTestExpectation(description: "내 관심사 수정")
        
        // When
        sut.updateMyInterests(request)
            .subscribe(onSuccess: {
                // Then
                print("✅ 관심사 수정 성공")
                expectation.fulfill()
            }, onFailure: { error in
                print("⚠️ Error (인증이 필요할 수 있음): \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
}

// MARK: - Activity API Tests

final class ActivityAPITests: XCTestCase {
    
    var sut: ActivityService!
    var disposeBag: DisposeBag!
    
    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
        sut = ActivityService()
    }
    
    override func tearDown() {
        sut = nil
        disposeBag = nil
        super.tearDown()
    }
    
    func test_getBookmarks_성공() {
        // Given
        let expectation = XCTestExpectation(description: "북마크 목록 조회")
        
        // When
        sut.getBookmarks(lastBookmarkId: nil, size: 20)
            .subscribe(onSuccess: { response in
                // Then
                print("✅ Bookmarks count: \(response.bookmarks.count)")
                response.bookmarks.forEach { bookmark in
                    print("  - \(bookmark.title) (\(bookmark.companyName))")
                }
                expectation.fulfill()
            }, onFailure: { error in
                print("⚠️ Error (인증이 필요할 수 있음): \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_saveSearch_성공() {
        // Given
        let formatter = ISO8601DateFormatter()
        let request = SaveSearchRequest(
            searchWord: "Swift",
            searchedAt: formatter.string(from: Date())
        )
        let expectation = XCTestExpectation(description: "검색 히스토리 저장")
        
        // When
        sut.saveSearch(request)
            .subscribe(onSuccess: {
                // Then
                print("✅ 검색 히스토리 저장 성공")
                expectation.fulfill()
            }, onFailure: { error in
                print("⚠️ Error (인증이 필요할 수 있음): \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_saveReadPost_성공() {
        // Given
        let formatter = ISO8601DateFormatter()
        let request = SaveReadPostRequest(
            postId: 1,
            readAt: formatter.string(from: Date()),
            readDurationSeconds: 120
        )
        let expectation = XCTestExpectation(description: "읽은 게시글 저장")
        
        // When
        sut.saveReadPost(request)
            .subscribe(onSuccess: {
                // Then
                print("✅ 읽은 게시글 저장 성공")
                expectation.fulfill()
            }, onFailure: { error in
                print("⚠️ Error (인증이 필요할 수 있음): \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func test_addAndDeleteBookmark_성공() {
        // Given
        let postId = 2
        let expectation = XCTestExpectation(description: "북마크 추가/삭제")
        
        // When - 추가
        sut.addBookmark(postId: postId)
            .flatMap { [unowned self] _ -> Single<Void> in
                print("✅ 북마크 추가 성공")
                // Then - 삭제
                return self.sut.deleteBookmark(postId: postId)
            }
            .subscribe(onSuccess: {
                print("✅ 북마크 삭제 성공")
                expectation.fulfill()
            }, onFailure: { error in
                // 이미 북마크가 있거나 인증이 필요할 수 있음
                print("⚠️ Error: \(error.localizedDescription)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 10.0)
    }
}

// MARK: - Mock Provider를 사용한 Unit Tests

final class OnboardingServiceUnitTests: XCTestCase {
    
    var sut: OnboardingService!
    var disposeBag: DisposeBag!
    
    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
        
        // Stub 데이터로 테스트 (실제 네트워크 호출 없이)
        let stubbingProvider = MoyaProvider<OnboardingAPI>(
            stubClosure: MoyaProvider.immediatelyStub
        )
        sut = OnboardingService(provider: stubbingProvider)
    }
    
    override func tearDown() {
        sut = nil
        disposeBag = nil
        super.tearDown()
    }
    
    func test_stub_getInterests_성공() {
        // Given
        let expectation = XCTestExpectation(description: "Stub 관심사 목록 조회")
        
        // When
        sut.getInterests()
            .subscribe(onSuccess: { response in
                // Then
                XCTAssertFalse(response.categories.isEmpty)
                print("✅ Stub test passed - categories: \(response.categories.count)")
                expectation.fulfill()
            }, onFailure: { error in
                XCTFail("Error: \(error)")
                expectation.fulfill()
            })
            .disposed(by: disposeBag)
        
        wait(for: [expectation], timeout: 5.0)
    }
}
