import UIKit

// MARK: - Blog Post Model

struct BlogPost {
    let id: String
    let blogName: String
    let blogIconColor: UIColor
    let title: String
    let summary: String
    let author: String
    let date: String
    let tags: [String]
    var url: String?
    var fullContent: String?
    var isBookmarked: Bool = false
}

// MARK: - Blog Post Extensions

extension BlogPost {
    // 더미 데이터 생성
    static func mockPosts() -> [BlogPost] {
        return [
            BlogPost(
                id: "1",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "오픈 채팅방 모집 글이 바이럴광고가 되고있다는 감시된 오픈 모으 🔥",
                summary: "모집광고가 바이럴광고로 오용되는 것을 감지하기 위해 우리 팀은 선정적인 표현이 담긴 광고성 모집글이 올라오는 것을 막기 위한...",
                author: "카카오",
                date: "3일 전",
                tags: ["추천", "Swift"],
                url: "https://tech.kakao.com"
            ),
            BlogPost(
                id: "2",
                blogName: "쿠팡",
                blogIconColor: .systemBlue,
                title: "쿠팡의 새로운 배송 시스템 개발기",
                summary: "더 빠르고 효율적인 배송을 위한 쿠팡의 기술적 도전과 혁신을 소개합니다...",
                author: "쿠팡",
                date: "1주 전",
                tags: ["Swift", "iOS"],
                url: "https://medium.com/coupang-engineering"
            ),
            BlogPost(
                id: "3",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "네이버 웹툰 뷰어 최적화 과정",
                summary: "수백만 사용자에게 더 나은 경험을 제공하기 위한 네이버 웹툰 팀의 최적화 여정...",
                author: "네이버",
                date: "5일 전",
                tags: ["디자인"],
                url: "https://d2.naver.com"
            ),
            BlogPost(
                id: "4",
                blogName: "배달의민족",
                blogIconColor: .systemTeal,
                title: "배민 앱의 새로운 UI/UX 개선",
                summary: "사용자 중심의 디자인으로 더 나은 주문 경험을 만들기 위한 배민 디자인팀의 이야기...",
                author: "배달의민족",
                date: "2일 전",
                tags: ["Android"],
                url: "https://techblog.woowahan.com"
            ),
            BlogPost(
                id: "5",
                blogName: "토스",
                blogIconColor: .systemIndigo,
                title: "토스의 금융 서비스 혁신과 기술",
                summary: "간편하고 안전한 금융 서비스를 만들기 위한 토스의 기술적 접근...",
                author: "토스",
                date: "4일 전",
                tags: ["Swift", "iOS"],
                url: "https://toss.tech"
            )
        ]
    }
}
