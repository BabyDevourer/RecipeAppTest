// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RecipeHub",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(name: "RecipeHub", targets: ["RecipeHub"])
    ],
    targets: [
        .executableTarget(
            name: "RecipeHub",
            path: "RecipeHub",
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "RecipeHub.app/Info.plist"
                ])
            ]
        ),
        .testTarget(
            name: "RecipeHubTests",
            dependencies: ["RecipeHub"],
            path: "Tests/RecipeHubTests"
        )
    ]
)
