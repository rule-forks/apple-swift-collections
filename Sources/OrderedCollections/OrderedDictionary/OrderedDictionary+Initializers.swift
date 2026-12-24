// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2021 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension OrderedDictionary {
    @inlinable
    @inline(__always)
    public init() {
        self._keys = OrderedSet()
        self._values = []
    }

    @inlinable
    @inline(__always)
    public init(minimumCapacity: Int, persistent: Bool = false) {
        self._keys = OrderedSet(minimumCapacity: minimumCapacity, persistent: persistent)
        self._values = []
        _values.reserveCapacity(minimumCapacity)
    }
}

extension OrderedDictionary {
    @_disfavoredOverload
    @inlinable
    public init(
        uniqueKeysWithValues keysAndValues: some Swift.Sequence<(key: Key, value: Value)>
    ) {
        if let keysAndValues = _specialize(
            keysAndValues,
            for: Dictionary<Key, Value>.self
        ) {
            self.init(_uncheckedUniqueKeysWithValues: keysAndValues)
            return
        }
        self.init()
        reserveCapacity(keysAndValues.underestimatedCount)
        for (key, value) in keysAndValues {
            guard _keys._append(key).inserted else {
                preconditionFailure("Duplicate key: '\(key)'")
            }
            _values.append(value)
        }
    }

    @inlinable
    public init(
        uniqueKeysWithValues keysAndValues: some Swift.Sequence<(Key, Value)>
    ) {
        self.init()
        reserveCapacity(keysAndValues.underestimatedCount)
        for (key, value) in keysAndValues {
            guard _keys._append(key).inserted else {
                preconditionFailure("Duplicate key: '\(key)'")
            }
            _values.append(value)
        }
    }
}

extension OrderedDictionary {
    @inlinable
    public init(
        uniqueKeys keys: some Swift.Sequence<Key>,
        values: some Swift.Sequence<Value>
    ) {
        let keys = ContiguousArray(keys)
        let values = ContiguousArray(values)
        precondition(
            keys.count == values.count,
            "Mismatching element counts between keys and values"
        )
        self._keys = .init(keys)
        self._values = values
        precondition(_keys.count == _values.count, "Duplicate keys")
        _checkInvariants()
    }
}

extension OrderedDictionary {
    @_disfavoredOverload
    @inlinable
    @inline(__always)
    public init(
        _ keysAndValues: some Swift.Sequence<(key: Key, value: Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        self.init()
        try self.merge(keysAndValues, uniquingKeysWith: combine)
    }

    @inlinable
    @inline(__always)
    public init(
        _ keysAndValues: some Swift.Sequence<(Key, Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        self.init()
        try self.merge(keysAndValues, uniquingKeysWith: combine)
    }
}

extension OrderedDictionary {
    @inlinable
    public init<S: Swift.Sequence>(
        grouping values: S,
        by keyForValue: (S.Element) throws -> Key
    ) rethrows where Value: RangeReplaceableCollection, Value.Element == S.Element {
        try self.init(_grouping: values, by: keyForValue)
    }

    @inlinable
    public init<S: Swift.Sequence>(
        grouping values: S,
        by keyForValue: (S.Element) throws -> Key
    ) rethrows where Value == [S.Element] {
        try self.init(_grouping: values, by: keyForValue)
    }

    @inlinable
    internal init<S: Swift.Sequence>(
        _grouping values: S,
        by keyForValue: (S.Element) throws -> Key
    ) rethrows where Value: RangeReplaceableCollection, Value.Element == S.Element {
        self.init()
        for value in values {
            let key = try keyForValue(value)
            self.updateValue(forKey: key, default: Value()) { array in
                array.append(value)
            }
        }
    }
}

extension OrderedDictionary {
    @inlinable
    internal init(
        _uncheckedUniqueKeysWithValues keysAndValues:
            some Swift.Sequence<(key: Key, value: Value)>
    ) {
        self.init()
        reserveCapacity(keysAndValues.underestimatedCount)
        for (key, value) in keysAndValues {
            _keys._appendNew(key)
            _values.append(value)
        }
        _checkInvariants()
    }

    @_disfavoredOverload
    @inlinable
    public init(
        uncheckedUniqueKeysWithValues keysAndValues:
            some Swift.Sequence<(key: Key, value: Value)>
    ) {
        #if DEBUG
            self.init(uniqueKeysWithValues: keysAndValues)
        #else
            self.init(_uncheckedUniqueKeysWithValues: keysAndValues)
        #endif
    }

    @inlinable
    public init(
        uncheckedUniqueKeysWithValues keysAndValues: some Swift.Sequence<(Key, Value)>
    ) {
        let keysAndValues = keysAndValues.lazy.map { (key: $0.0, value: $0.1) }
        self.init(uncheckedUniqueKeysWithValues: keysAndValues)
    }
}

extension OrderedDictionary {
    @inlinable
    @inline(__always)
    public init(
        uncheckedUniqueKeys keys: some Swift.Sequence<Key>,
        values: some Swift.Sequence<Value>
    ) {
        #if DEBUG
            self.init(uniqueKeys: keys, values: values)
        #else
            self._keys = .init(uncheckedUniqueElements: keys)
            self._values = .init(values)
            precondition(_keys.count == _values.count)
            _checkInvariants()
        #endif
    }
}
