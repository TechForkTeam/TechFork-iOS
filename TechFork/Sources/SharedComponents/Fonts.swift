//
//  Fonts.swift
//  Starbucks
//
//  Created by 박현규 on 3/19/25.
//

import UIKit

extension UIFont {

    enum NanumSquareNeo: String {
        case extraBold = "NanumSquareNeoTTF-dEb"
        case bold      = "NanumSquareNeoTTF-cBd"
        case heavy     = "NanumSquareNeoTTF-eHv"
        case regular   = "NanumSquareNeoTTF-bRg"
        case light     = "NanumSquareNeoTTF-aLt"

        /// 기본 생성
        func font(size: CGFloat) -> UIFont {
            // SwiftGen 등으로 생성된 폰트 헬퍼가 있다면 우선 사용
            #if canImport(UIKit)
            if let swiftGenFont = Self.swiftGenUIFont(name: rawValue, size: size) {
                return swiftGenFont
            }
            #endif
            // 일반 이름 기반 생성 (fallback)
            guard let customFont = UIFont(name: rawValue, size: size) else {
                // 폰트를 찾을 수 없는 경우 시스템 폰트로 fallback
                print("⚠️ Warning: Custom font '\(rawValue)' not found. Using system font instead.")
                return UIFont.systemFont(ofSize: size)
            }
            return customFont
        }

        /// Dynamic Type 스케일 적용 버전
        func font(size: CGFloat, textStyle: UIFont.TextStyle) -> UIFont {
            let base = font(size: size)
            return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: base)
        }

        // MARK: - SwiftGen(옵션) 연동용 내부 헬퍼
        private static func swiftGenUIFont(name: String, size: CGFloat) -> UIFont? {
            // 프로젝트에 SwiftGen Fonts를 쓰는 경우 예시:
            // return DivaryFontFamily.NanumSquareNeo(name)?.uiFont(size: size)
            // ↑ 실제 생성된 API에 맞춰 수정하세요.
            return nil
        }
    }

    // 편의 생성자들 (SwiftUI와 동일 네이밍)
    static func nanumSquareNeoLight(_ size: CGFloat)      -> UIFont { NanumSquareNeo.light.font(size: size) }
    static func nanumSquareNeoRegular(_ size: CGFloat)    -> UIFont { NanumSquareNeo.regular.font(size: size) }
    static func nanumSquareNeoBold(_ size: CGFloat)       -> UIFont { NanumSquareNeo.bold.font(size: size) }
    static func nanumSquareNeoHeavy(_ size: CGFloat)      -> UIFont { NanumSquareNeo.heavy.font(size: size) }
    static func nanumSquareNeoExtraBold(_ size: CGFloat)  -> UIFont { NanumSquareNeo.extraBold.font(size: size) }

    // Dynamic Type 대응 버전 (텍스트 스타일 지정)
    static func nanumSquareNeoLight(_ size: CGFloat, style: UIFont.TextStyle)     -> UIFont { NanumSquareNeo.light.font(size: size, textStyle: style) }
    static func nanumSquareNeoRegular(_ size: CGFloat, style: UIFont.TextStyle)   -> UIFont { NanumSquareNeo.regular.font(size: size, textStyle: style) }
    static func nanumSquareNeoBold(_ size: CGFloat, style: UIFont.TextStyle)      -> UIFont { NanumSquareNeo.bold.font(size: size, textStyle: style) }
    static func nanumSquareNeoHeavy(_ size: CGFloat, style: UIFont.TextStyle)     -> UIFont { NanumSquareNeo.heavy.font(size: size, textStyle: style) }
    static func nanumSquareNeoExtraBold(_ size: CGFloat, style: UIFont.TextStyle) -> UIFont { NanumSquareNeo.extraBold.font(size: size, textStyle: style) }
}




