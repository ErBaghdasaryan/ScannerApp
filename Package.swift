// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AezakmiTest",
    platforms: [
        .iOS(.v15)
    ],
    dependencies: [
        .package(url: "https://github.com/sonbui/LanScan.git", from: "1.0.0"),
        .package(url: "https://github.com/airbnb/lottie-spm.git", from: "4.0.0")
    ],
    targets: []
)


