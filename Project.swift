import ProjectDescription

let project = Project(
    name: "TechFork",
    packages: [
        .package(url: "https://github.com/Moya/Moya.git", .exact("15.0.0")),
        .package(url: "https://github.com/ReactiveX/RxSwift.git", .upToNextMajor(from: "6.0.0")),
    ],
    settings: .settings(
        configurations: [
            .debug(name: "SecretOnly", xcconfig: .relativeToRoot("../TechFork-iOS/Configuration/Secret.xcconfig")),
            .release(
                name: "Release",
                xcconfig: .relativeToRoot("../TechFork-iOS/Configuration/Secret.xcconfig")
            )
        ]
    ),
    targets: [
        .target(
            name: "TechFork",
            destinations: .iOS,
            product: .app,
            bundleId: "io.tuist.TechFork",
            infoPlist: .extendingDefault(
                with: [
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": "",
                    ],
                    "API_URL": "$(API_URL)",
                ]
            ),
            sources: ["TechFork/Sources/**"],
            resources: ["TechFork/Resources/**"],
            dependencies: [
                .package(product: "Moya"),
                .package(product: "RxMoya"),
                .package(product: "RxSwift"),
            ],
            settings: .settings(
                base: [
                    "ENABLE_TESTABILITY": "YES"
                ]
            )
        ),
        .target(
            name: "TechForkTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "io.tuist.TechForkTests",
            infoPlist: .default,
            sources: ["TechFork/Tests/**"],
            resources: [],
            dependencies: [
                .target(name: "TechFork"),
                .package(product: "Moya"),
                .package(product: "RxMoya"),
                .package(product: "RxSwift"),
            ]
        ),
    ]
)
