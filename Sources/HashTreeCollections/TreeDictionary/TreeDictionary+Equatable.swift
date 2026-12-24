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

public import Hash_Trie
#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension TreeDictionary: Equatable where Value: Equatable {
    @inlinable
    public static func == (left: Self, right: Self) -> Bool {
        left._trie == right._trie
    }
}

extension TreeDictionary: Swift::Hashable where Value: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        var commutativeHash = 0
        for (key, value) in self {
            var elementHasher = hasher
            elementHasher.combine(key)
            elementHasher.combine(value)
            commutativeHash ^= elementHasher.finalize()
        }
        hasher.combine(commutativeHash)
    }
}

extension TreeDictionary: ExpressibleByDictionaryLiteral {
    @inlinable
    public init(dictionaryLiteral elements: (Key, Value)...) {
        self.init(uniqueKeysWithValues: elements)
    }
}

#if !$Embedded
    extension TreeDictionary: CustomStringConvertible {
        public var description: Swift::String {
            _dictionaryDescription(for: self)
        }
    }

    extension TreeDictionary: CustomDebugStringConvertible {
        public var debugDescription: Swift::String {
            description
        }
    }

    extension TreeDictionary: CustomReflectable {
        public var customMirror: Mirror {
            Mirror(self, unlabeledChildren: self, displayStyle: .dictionary)
        }
    }
#endif
