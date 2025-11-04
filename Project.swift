import ProjectDescription

let project = Project(
    name: "TechFork",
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
                ]
            ),
            sources: ["TechFork/Sources/**"],
            resources: ["TechFork/Resources/**"],
            dependencies: []
        ),
        .target(
            name: "TechForkTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "io.tuist.TechForkTests",
            infoPlist: .default,
            sources: ["TechFork/Tests/**"],
            resources: [],
            dependencies: [.target(name: "TechFork")]
        ),
    ]
)
