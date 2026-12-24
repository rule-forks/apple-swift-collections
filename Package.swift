// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-swift-collections",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "BasicContainers", targets: ["BasicContainers"]),
        .library(name: "BitCollections", targets: ["BitCollections"]),
        .library(name: "Collections", targets: ["Collections"]),
        .library(name: "ContainersPreview", targets: ["ContainersPreview"]),
        .library(name: "DequeModule", targets: ["DequeModule"]),
        .library(name: "HashTreeCollections", targets: ["HashTreeCollections"]),
        .library(name: "HeapModule", targets: ["HeapModule"]),
        .library(name: "OrderedCollections", targets: ["OrderedCollections"]),
        .library(name: "SortedCollections", targets: ["SortedCollections"]),
        .library(name: "SpanPreview", targets: ["SpanPreview"]),
        .library(name: "TrailingElementsModule", targets: ["TrailingElementsModule"]),
        .library(name: "_RopeModule", targets: ["_RopeModule"]),
    ],
    traits: [
        .trait(name: "UnstableContainersPreview", description: "The Container protocols and their algorithms, which may change in any version"),
        .trait(name: "UnstableHashedContainers", description: "BasicContainers: sets and dictionaries of move-only elements, which may change in any version"),
        .trait(name: "UnstableSortedCollections", description: "SortedSet and SortedDictionary, which may change in any version"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/bit", branch: "main", traits: ["Vector"]),
        .package(url: "https://github.com/rule-codes/bitset", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Ring"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/dictionary", branch: "main", traits: ["Persistent"]),
        .package(url: "https://github.com/rule-codes/empty", branch: "main"),
        .package(url: "https://github.com/rule-codes/hash-table", branch: "main"),
        .package(url: "https://github.com/rule-codes/hash-trie", branch: "main"),
        .package(url: "https://github.com/rule-codes/heap", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemorySmall"]),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(url: "https://github.com/rule-codes/set", branch: "main", traits: ["Persistent"]),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Memory"]),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
    ],
    targets: [
        .target(
            name: "_CollectionsTestSupport",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .target(name: "ContainersPreview"),
                .target(name: "BasicContainers"),
                .target(name: "DequeModule"),
                .target(name: "SpanPreview"),
            ],
            path: "Tests/_CollectionsTestSupport",
            linkerSettings: [
                .linkedFramework("XCTest", .when(platforms: [.macOS, .iOS, .watchOS, .tvOS]))
            ]
        ),
        .testTarget(
            name: "CollectionsTestSupportTests",
            dependencies: [
                .target(name: "_CollectionsTestSupport")
            ]
        ),
        .target(
            name: "InternalCollectionsUtilities"
        ),
        .target(
            name: "BasicContainers",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .target(name: "SpanPreview"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "BasicContainersTests",
            dependencies: [
                .target(name: "BasicContainers"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "BitCollections",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .product(name: "Bit Vector", package: "bit"),
                .product(name: "Bitset", package: "bitset"),
            ]
        ),
        .testTarget(
            name: "BitCollectionsTests",
            dependencies: [
                .target(name: "BitCollections"),
                .target(name: "_CollectionsTestSupport"),
                .target(name: "OrderedCollections"),
            ]
        ),
        .target(
            name: "ContainersPreview",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .target(name: "BasicContainers"),
                .target(name: "DequeModule"),
                .target(name: "SpanPreview"),
                .product(name: "Ownership", package: "ownership"),
            ]
        ),
        .testTarget(
            name: "ContainersTests",
            dependencies: [
                .target(name: "ContainersPreview"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "DequeModule",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .target(name: "SpanPreview"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "DequeTests",
            dependencies: [
                .target(name: "DequeModule"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "HashTreeCollections",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Dictionary Persistent", package: "dictionary"),
                .product(name: "Empty", package: "empty"),
                .product(name: "Hash Trie", package: "hash-trie"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Set Persistent", package: "set"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "HashTreeCollectionsTests",
            dependencies: [
                .target(name: "HashTreeCollections"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "HeapModule",
            dependencies: [
                .product(name: "Heap Double Ended", package: "heap"),
                .product(name: "Index", package: "index"),
                .product(name: "Ownership", package: "ownership"),
            ]
        ),
        .testTarget(
            name: "HashTreeCollections Fork Tests",
            dependencies: [
                .target(name: "HashTreeCollections")
            ],
            path: "Fork Tests/HashTreeCollections"
        ),
        .testTarget(
            name: "HeapTests",
            dependencies: [
                .target(name: "HeapModule"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .testTarget(
            name: "HeapModule Fork Tests",
            dependencies: [
                .target(name: "HeapModule")
            ],
            path: "Fork Tests/HeapModule"
        ),
        .target(
            name: "OrderedCollections",
            dependencies: [
                .target(name: "InternalCollectionsUtilities"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Set", package: "set"),
                .product(name: "Set Ordered", package: "set"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "OrderedCollectionsTests",
            dependencies: [
                .target(name: "OrderedCollections"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .testTarget(
            name: "OrderedCollections Fork Tests",
            dependencies: [
                .target(name: "OrderedCollections")
            ],
            path: "Fork Tests/OrderedCollections"
        ),
        .target(
            name: "_RopeModule",
            dependencies: [
                .target(name: "InternalCollectionsUtilities")
            ],
            path: "Sources/RopeModule"
        ),
        .testTarget(
            name: "RopeModuleTests",
            dependencies: [
                .target(name: "_RopeModule"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "SpanPreview",
            dependencies: [
                .target(name: "InternalCollectionsUtilities")
            ]
        ),
        .testTarget(
            name: "SpanPreviewTests",
            dependencies: [
                .target(name: "SpanPreview"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "TrailingElementsModule",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
            ]
        ),
        .testTarget(
            name: "TrailingElementsTests",
            dependencies: [
                .target(name: "TrailingElementsModule"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .testTarget(
            name: "TrailingElementsModule Fork Tests",
            dependencies: [
                .target(name: "TrailingElementsModule")
            ],
            path: "Fork Tests/TrailingElementsModule"
        ),
        .target(
            name: "SortedCollections",
            dependencies: [
                .target(name: "InternalCollectionsUtilities")
            ]
        ),
        .testTarget(
            name: "SortedCollectionsTests",
            dependencies: [
                .target(name: "SortedCollections"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
        .target(
            name: "Collections",
            dependencies: [
                .target(name: "BitCollections"),
                .target(name: "DequeModule"),
                .target(name: "HashTreeCollections"),
                .target(name: "HeapModule"),
                .target(name: "OrderedCollections"),
                .target(name: "_RopeModule"),
            ]
        ),
        .testTarget(
            name: "CollectionsModuleTests",
            dependencies: [
                .target(name: "Collections"),
                .target(name: "_CollectionsTestSupport"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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

for target in package.targets where target.type == .test {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}

// Apple's tests, and Apple's modules that do not stand on a rule.codes package yet, build with Apple's own settings.
// A module leaves this list when its sources are replaced.
let apple = [
    "_CollectionsTestSupport",
    "CollectionsTestSupportTests",
    "InternalCollectionsUtilities",
    "BasicContainers",
    "BasicContainersTests",
    "BitCollectionsTests",
    "ContainersPreview",
    "ContainersTests",
    "DequeTests",
    "HashTreeCollectionsTests",
    "HeapTests",
    "OrderedCollectionsTests",
    "_RopeModule",
    "RopeModuleTests",
    "SpanPreview",
    "SpanPreviewTests",
    "TrailingElementsTests",
    "SortedCollections",
    "SortedCollectionsTests",
    "Collections",
    "CollectionsModuleTests",
]
for target in package.targets where apple.contains(target.name) {
    target.swiftSettings = [
        .define("COLLECTIONS_RANDOMIZED_TESTING"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.0: macOS 10.14.4, iOS 12.2, watchOS 5.2, tvOS 12.2"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.1: macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.6: macOS 12.3, iOS 15.4, watchOS 8.5, tvOS 15.4"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.7: macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.8: macOS 13.3, iOS 16.4, watchOS 9.4, tvOS 16.4"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.9: macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 5.10: macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4, visionOS 1.1"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 6.0: macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, visionOS 2.0"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 6.1: macOS 15.4, iOS 18.4, watchOS 11.4, tvOS 18.4, visionOS 2.4"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 6.2: macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 6.3: macOS 26.4, iOS 26.4, watchOS 26.4, tvOS 26.4, visionOS 26.4"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 6.4: macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0"),
        .enableExperimentalFeature("AvailabilityMacro=SwiftStdlib 6.5: macOS 9999, iOS 9999, watchOS 9999, tvOS 9999, visionOS 9999"),
        .strictMemorySafety(),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableExperimentalFeature("BuiltinModule"),
        .enableExperimentalFeature("Lifetimes"),
        .enableExperimentalFeature("InoutLifetimeDependence"),
        .enableExperimentalFeature("SuppressedAssociatedTypesWithDefaults"),
    ]
}
