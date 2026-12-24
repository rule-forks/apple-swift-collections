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

extension TreeDictionary {
    @inlinable
    public mutating func merge(
        _ keysAndValues: TreeDictionary,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        _invalidateIndices()
        for (key, value) in keysAndValues {
            try _merge(value, forKey: key, uniquingKeysWith: combine)
        }
    }

    @inlinable
    public mutating func merge(
        _ keysAndValues: __owned some Swift.Sequence<(Key, Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        for (key, value) in keysAndValues {
            _invalidateIndices()
            try _merge(value, forKey: key, uniquingKeysWith: combine)
        }
    }

    @_disfavoredOverload
    @inlinable
    public mutating func merge(
        _ keysAndValues: __owned some Swift.Sequence<Element>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        try merge(
            keysAndValues.lazy.map { ($0.key, $0.value) },
            uniquingKeysWith: combine
        )
    }

    @inlinable
    internal mutating func _merge(
        _ value: Value,
        forKey key: Key,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        let member = _Member(key)
        guard _trie.contains(key: member) else {
            _trie.insert(key: member, value: value)
            return
        }
        _ = try _trie.modify(key: member) { old in
            old = try combine(old, value)
        }
    }

    @inlinable
    public func merging(
        _ other: TreeDictionary,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows -> Self {
        var copy = self
        try copy.merge(other, uniquingKeysWith: combine)
        return copy
    }

    @inlinable
    public func merging(
        _ other: __owned some Swift.Sequence<(Key, Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows -> Self {
        var copy = self
        try copy.merge(other, uniquingKeysWith: combine)
        return copy
    }

    @_disfavoredOverload
    @inlinable
    public func merging(
        _ other: __owned some Swift.Sequence<Element>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows -> Self {
        var copy = self
        try copy.merge(other, uniquingKeysWith: combine)
        return copy
    }
}
