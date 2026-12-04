// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "XiaozhuFuelDomain",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "XiaozhuFuelDomain", targets: ["XiaozhuFuelDomain"])
    ],
    targets: [
        .target(
            name: "XiaozhuFuelDomain",
            path: "XiaozhuFuel/Domain",
            exclude: [
                "README.md",
                "Models/README.md",
                "Validation/README.md",
                "FuelCalculation/README.md"
            ]
        ),
        .testTarget(
            name: "XiaozhuFuelDomainTests",
            dependencies: ["XiaozhuFuelDomain"],
            path: "XiaozhuFuelTests",
            exclude: [
                "README.md",
                "FuelCalculationTests/README.md",
                "ValidationTests/README.md"
            ]
        )
    ]
)
