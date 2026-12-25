// swift-tools-version: 6.0

import PackageDescription

let version = "1.5.1"
let repo = "https://github.com/pydetech/appspike-sdk-ios-dist"

let package = Package(
    name: "AppSpikeSDK",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "AppSpikeSDKCore",
            targets: ["AppSpikeSDKCore"]
        ),
        .library(
            name: "AppSpikeSDKRemoteConfig",
            targets: ["AppSpikeSDKRemoteConfig"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "AppSpikeSDKCore",
            url: "\(repo)/releases/download/\(version)/AppSpikeSDKCore.xcframework.zip",
            checksum: "7700ce5a8fb1e2e0973a3b2f422e3f1c2cb57615c3998efede1fe5a93a145dc4"
        ),
        .binaryTarget(
            name: "AppSpikeSDKRemoteConfig",
            url: "\(repo)/releases/download/\(version)/AppSpikeSDKRemoteConfig.xcframework.zip",
            checksum: "7486281a36372bdc820671045b587298079441ea83cf230e9c2ea55520c958c0"
        ),
    ]
)
