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

public import Cardinal
public import Hash_Trie

extension TreeDictionary {
    @inlinable
    public func mapValues<T>(_ transform: (Value) throws -> T) rethrows -> TreeDictionary<Key, T> {
        TreeDictionary<Key, T>(_trie: try _trie.compactMap(values: { _, value in try transform(value) }))
    }

    @inlinable
    public func compactMapValues<T>(_ transform: (Value) throws -> T?) rethrows -> TreeDictionary<Key, T> {
        TreeDictionary<Key, T>(_trie: try _trie.compactMap(values: { _, value in try transform(value) }))
    }
}

extension TreeDictionary {
    @inlinable
    public func filter(_ isIncluded: (Element) throws -> Bool) rethrows -> Self {
        let kept = try _trie.filter { try isIncluded((key: $0.key.base, value: $0.value)) }
        guard Int(clamping: kept.count) != count else { return self }
        return TreeDictionary(_trie: kept)
    }

    @inlinable
    public mutating func removeAll(where shouldBeRemoved: (Element) throws -> Bool) rethrows {
        self = try filter { try !shouldBeRemoved($0) }
    }
}
