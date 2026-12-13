// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "bluesky",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Bluesky", targets: ["Bluesky"]),
        .library(name: "Bluesky HTTP Client", targets: ["Bluesky HTTP Client"]),
        .library(name: "Bluesky Test Support", targets: ["Bluesky Test Support"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Bluesky HTTP Client: the origins and the session's or the service's authorization over http-client")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "Form", "JSON"]),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["IETF_RFC_3339", "Macros"]),
        .package(url: "https://github.com/rule-codes/form", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
    ],
    targets: [
        .target(
            name: "Bluesky",
            dependencies: [
                .product(name: "Interface", package: "interface"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Form", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON IETF RFC 3339", package: "json"),
                .product(name: "Form", package: "form"),
                .product(name: "Form Macros", package: "form"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Bluesky HTTP Client",
            dependencies: [
                .target(name: "Bluesky"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Bluesky Test Support",
            dependencies: [
                .target(name: "Bluesky"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Bluesky Tests",
            dependencies: [
                .target(name: "Bluesky"),
                .target(name: "Bluesky HTTP Client"),
                .target(name: "Bluesky Test Support"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "JSON", package: "json"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
