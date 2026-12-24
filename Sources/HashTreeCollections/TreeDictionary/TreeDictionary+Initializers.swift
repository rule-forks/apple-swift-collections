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

public import Dictionary_Persistent
public import Hash_Trie
public import Set_Persistent
#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension TreeDictionary {
    @inlinable
    public init() {
        self.init(_dictionary: .init())
    }

    @inlinable
    public init(_ other: TreeDictionary<Key, Value>) {
        self = other
    }

    @inlinable
    public init(_ other: Swift::Dictionary<Key, Value>) {
        self.init(_uniqueKeysWithValues: other)
    }

    @inlinable
    public init(keys: TreeSet<Key>, valueGenerator valueTransform: (Key) throws -> Value) rethrows {
        self.init(_trie: try keys._set.trie.compactMap(values: { key, _ in try valueTransform(key.base) }))
    }

    @inlinable
    public init(uniqueKeysWithValues keysAndValues: some Swift.Sequence<(Key, Value)>) {
        self.init()
        for item in keysAndValues {
            let replaced = _trie.insert(key: _Member(item.0), value: item.1)
            precondition(replaced == nil, "Duplicate key: '\(item.0)'")
        }
    }

    @_disfavoredOverload
    @inlinable
    public init(uniqueKeysWithValues keysAndValues: some Swift.Sequence<Element>) {
        if let keysAndValues = _specialize(keysAndValues, for: Self.self) {
            self = keysAndValues
            return
        }
        if let keysAndValues = _specialize(keysAndValues, for: Swift::Dictionary<Key, Value>.self) {
            self.init(keysAndValues)
            return
        }
        self.init(_uniqueKeysWithValues: keysAndValues)
    }

    @inlinable
    internal init(_uniqueKeysWithValues keysAndValues: some Swift.Sequence<Element>) {
        self.init()
        for item in keysAndValues {
            let replaced = _trie.insert(key: _Member(item.key), value: item.value)
            precondition(replaced == nil, "Duplicate key: '\(item.key)'")
        }
    }

    public init(
        _ keysAndValues: some Swift.Sequence<(Key, Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        self.init()
        try self.merge(keysAndValues, uniquingKeysWith: combine)
    }

    @_disfavoredOverload
    public init(
        _ keysAndValues: some Swift.Sequence<Element>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        try self.init(
            keysAndValues.lazy.map { ($0.key, $0.value) },
            uniquingKeysWith: combine
        )
    }
}

extension TreeDictionary {
    @inlinable @inline(__always)
    public init<S: Swift.Sequence>(
        grouping values: S,
        by keyForValue: (S.Element) throws -> Key
    ) rethrows
    where Value: RangeReplaceableCollection, Value.Element == S.Element {
        try self.init(_grouping: values, by: keyForValue)
    }

    @inlinable @inline(__always)
    public init<S: Swift.Sequence>(
        grouping values: S,
        by keyForValue: (S.Element) throws -> Key
    ) rethrows
    where Value == [S.Element] {
        try self.init(_grouping: values, by: keyForValue)
    }

    @inlinable
    internal init<S: Swift.Sequence>(
        _grouping values: S,
        by keyForValue: (S.Element) throws -> Key
    ) rethrows
    where Value: RangeReplaceableCollection, Value.Element == S.Element {
        self.init()
        for value in values {
            let key = try keyForValue(value)
            self.updateValue(forKey: key, default: Value()) { array in
                array.append(value)
            }
        }
    }
}
