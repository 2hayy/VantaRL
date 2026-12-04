// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VantaRL",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "VantaRL", targets: ["VantaRL"])],
    targets: [
        .executableTarget(
            name: "VantaRL",
            path: ".",
            exclude: ["README.md", "codemagic.yaml", "build_app.sh", "Package.swift"],
            sources: ["VantaRLApp.swift"]
        )
    ]
)
