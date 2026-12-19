// swift-tools-version: 6.0

import PackageDescription

let version = "1.5.0"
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
            checksum: "fc898e7ce7d71c63566e2d397695b0f62573ff8470d171203a7b3a4ed273869a"
        ),
        .binaryTarget(
            name: "AppSpikeSDKRemoteConfig",
            url: "\(repo)/releases/download/\(version)/AppSpikeSDKRemoteConfig.xcframework.zip",
            checksum: "7d0084ef368f9c8c0f3d24aed5e5051c875d95c083fd734e21514047c32517c8"
        ),
    ]
)
