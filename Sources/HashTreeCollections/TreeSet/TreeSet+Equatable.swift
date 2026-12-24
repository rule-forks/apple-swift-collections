// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2019 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if !COLLECTIONS_SINGLE_MODULE
    public import InternalCollectionsUtilities
#endif

extension TreeSet: Equatable {
    @inlinable
    public static func == (left: Self, right: Self) -> Bool {
        left.isEqualSet(to: right)
    }
}

extension TreeSet: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        let copy = hasher
        let seed = copy.finalize()

        var hash = 0
        for member in self {
            hash ^= member._rawHashValue(seed: seed)
        }
        hasher.combine(hash)
    }
}

extension TreeSet: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: Element...) {
        self.init(elements)
    }
}

extension TreeSet: _UniqueCollection {}

#if !$Embedded
    extension TreeSet: CustomStringConvertible {
        public var description: Swift::String {
            _arrayDescription(for: self)
        }
    }

    extension TreeSet: CustomDebugStringConvertible {
        public var debugDescription: Swift::String {
            description
        }
    }

    extension TreeSet: CustomReflectable {
        public var customMirror: Mirror {
            Mirror(self, unlabeledChildren: self, displayStyle: .set)
        }
    }

    extension TreeSet: Encodable where Element: Encodable {
        @inlinable
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(contentsOf: self)
        }
    }

    extension TreeSet: Decodable where Element: Decodable {
        @inlinable
        public init(from decoder: any Decoder) throws {
            self.init()

            var container = try decoder.unkeyedContainer()
            while !container.isAtEnd {
                let element = try container.decode(Element.self)
                guard self.insert(element).inserted else {
                    let context = DecodingError.Context(
                        codingPath: container.codingPath,
                        debugDescription: "Decoded elements aren't unique (first duplicate at offset \(self.count))"
                    )
                    throw DecodingError.dataCorrupted(context)
                }
            }
        }
    }
#endif
