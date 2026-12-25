// swift-tools-version: 5.9
// Yalnız Mac'te test içindir (`swift test --package-path ios/Ozet`). Uygulama ve uzantı aynı
// dosyaları kendi hedeflerinde derler.
import PackageDescription

let package = Package(
  name: "Ozet",
  platforms: [.macOS(.v14), .iOS(.v17)],
  targets: [
    .target(name: "Ozet"),
    .testTarget(name: "OzetTests", dependencies: ["Ozet"]),
  ]
)
