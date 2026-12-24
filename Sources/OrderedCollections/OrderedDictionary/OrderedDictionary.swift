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

@frozen
public struct OrderedDictionary<Key: Hashable, Value> {
    @usableFromInline
    internal var _keys: OrderedSet<Key>

    @usableFromInline
    internal var _values: ContiguousArray<Value>

    @inlinable
    @inline(__always)
    internal init(
        _uniqueKeys keys: OrderedSet<Key>,
        values: ContiguousArray<Value>
    ) {
        self._keys = keys
        self._values = values
    }
}

extension OrderedDictionary {
    @inlinable
    @inline(__always)
    public var keys: OrderedSet<Key> { _keys }

    @inlinable
    @inline(__always)
    public var values: Values {
        get { Values(_base: self) }
        @inline(__always)
        _modify {
            var values = Values(_base: self)
            self = [:]
            defer { self = values._base }
            yield &values
        }
    }
}

extension OrderedDictionary {
    public typealias Index = Int

    @inlinable
    @inline(__always)
    public var isEmpty: Bool { _values.isEmpty }

    @inlinable
    @inline(__always)
    public var count: Int { _values.count }

    @inlinable
    @inline(__always)
    public func index(forKey key: Key) -> Int? {
        _keys.firstIndex(of: key)
    }
}

extension OrderedDictionary {
    @inlinable
    public subscript(key: Key) -> Value? {
        get {
            guard let index = _keys.firstIndex(of: key) else { return nil }
            return _values[index]
        }
        set {
            let (index, bucket) = _keys._find(key)
            switch (index, newValue) {
            case (let index?, let newValue?):
                _values[index] = newValue

            case (let index?, nil):
                _keys._removeExistingMember(at: index, in: bucket)
                _values.remove(at: index)

            case (nil, let newValue?):
                _keys._appendNew(key, in: bucket)
                _values.append(newValue)

            case (nil, nil):
                break
            }
            _checkInvariants()
        }
        @inline(__always)
        _modify {
            var value: Value?
            let (index, bucket) = _prepareForKeyingModify(key, &value)
            defer {
                _finalizeKeyingModify(key, index, bucket, &value)
            }
            yield &value
        }
    }

    @inlinable
    internal mutating func _prepareForKeyingModify(
        _ key: Key,
        _ value: inout Value?
    ) -> (index: Int?, bucket: OrderedSet<Key>._Bucket) {
        let (index, bucket) = _keys._find(key)

        if let index {
            _values.swapAt(index, _values.count - 1)
            value = _values.removeLast()
        }
        return (index, bucket)
    }

    @inlinable
    internal mutating func _finalizeKeyingModify(
        _ key: Key,
        _ index: Int?,
        _ bucket: OrderedSet<Key>._Bucket,
        _ value: inout Value?
    ) {
        switch (index, value) {
        case (let index?, let value?):
            _values.append(value)
            _values.swapAt(index, _values.count - 1)

        case (let index?, nil):
            if index < _values.count {
                let standin = _values.remove(at: index)
                _values.append(standin)
            }
            _keys._removeExistingMember(at: index, in: bucket)

        case (nil, let value?):
            _keys._appendNew(key, in: bucket)
            _values.append(value)

        case (nil, nil):
            break
        }
        _checkInvariants()
    }

    @inlinable
    public subscript(
        key: Key,
        default defaultValue: @autoclosure () -> Value
    ) -> Value {
        get {
            guard let offset = _keys.firstIndex(of: key) else { return defaultValue() }
            return _values[offset]
        }
        @inline(__always)
        _modify {
            var (index, value) = unsafe _prepareForDefaultedModify(key, defaultValue)
            defer {
                unsafe _finalizeDefaultedModify(index, &value)
            }
            yield &value
        }
    }

    @inlinable
    @unsafe
    internal mutating func _prepareForDefaultedModify(
        _ key: Key,
        _ defaultValue: () -> Value
    ) -> (index: Int, value: Value) {
        let (inserted, index) = _keys.append(key)
        if inserted {
            assert(index == _values.count)
            _values.append(defaultValue())
        }
        let value: Value = _values.withUnsafeMutableBufferPointer { buffer in
            assert(index < buffer.count)
            return unsafe (buffer.baseAddress! + index).move()
        }
        return (index, value)
    }

    @inlinable
    @unsafe
    internal mutating func _finalizeDefaultedModify(
        _ index: Int,
        _ value: inout Value
    ) {
        _values.withUnsafeMutableBufferPointer { buffer in
            assert(index < buffer.count)
            unsafe (buffer.baseAddress! + index).initialize(to: value)
        }
    }
}

extension OrderedDictionary {
    @inlinable
    @discardableResult
    public mutating func updateValue(_ value: Value, forKey key: Key) -> Value? {
        let (index, bucket) = _keys._find(key)
        if let index {
            let old = _values[index]
            _values[index] = value
            return old
        }
        _keys._appendNew(key, in: bucket)
        _values.append(value)
        return nil
    }

    @inlinable
    @discardableResult
    public mutating func updateValue(
        _ value: Value,
        forKey key: Key,
        insertingAt index: Int
    ) -> (originalMember: Value?, index: Int) {
        let (inserted, offset) = _keys.insert(key, at: index)
        if inserted {
            assert(offset == index)
            _values.insert(value, at: offset)
            return (nil, offset)
        }
        let old = _values[offset]
        _values[offset] = value
        return (old, offset)
    }

    @inlinable
    public mutating func updateValue<R>(
        forKey key: Key,
        default defaultValue: @autoclosure () -> Value,
        with body: (inout Value) throws -> R
    ) rethrows -> R {
        let (index, bucket) = _keys._find(key)
        if let index {
            return try body(&_values[index])
        }
        _keys._appendNew(key, in: bucket)
        _values.append(defaultValue())
        let i = _values.index(before: _values.endIndex)
        return try body(&_values[i])
    }

    @inlinable
    public mutating func updateValue<R>(
        forKey key: Key,
        insertingDefault defaultValue: @autoclosure () -> Value,
        at index: Int,
        with body: (inout Value) throws -> R
    ) rethrows -> R {
        let (existingIndex, bucket) = _keys._find(key)
        if let existingIndex {
            return try body(&_values[existingIndex])
        }
        _keys._insertNew(key, at: index, in: bucket)
        _values.insert(defaultValue(), at: index)
        return try body(&_values[index])
    }
}

extension OrderedDictionary {
    @inlinable
    @discardableResult
    public mutating func removeValue(forKey key: Key) -> Value? {
        let (idx, bucket) = _keys._find(key)
        guard let index = idx else { return nil }
        _keys._removeExistingMember(at: index, in: bucket)
        return _values.remove(at: index)
    }
}

extension OrderedDictionary {
    @_disfavoredOverload
    @inlinable
    public mutating func merge(
        _ keysAndValues: __owned some Swift.Sequence<(key: Key, value: Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        for (key, value) in keysAndValues {
            let (index, bucket) = _keys._find(key)
            if let index {
                try { $0 = try combine($0, value) }(&_values[index])
            } else {
                _keys._appendNew(key, in: bucket)
                _values.append(value)
            }
        }
    }

    @inlinable
    public mutating func merge(
        _ keysAndValues: __owned some Swift.Sequence<(Key, Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows {
        let mapped: LazyMapSequence =
            keysAndValues.lazy.map { (key: $0.0, value: $0.1) }
        try merge(mapped, uniquingKeysWith: combine)
    }

    @_disfavoredOverload
    @inlinable
    public __consuming func merging(
        _ other: __owned some Swift.Sequence<(key: Key, value: Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows -> Self {
        var copy = self
        try copy.merge(other, uniquingKeysWith: combine)
        return copy
    }

    @inlinable
    public __consuming func merging(
        _ other: __owned some Swift.Sequence<(Key, Value)>,
        uniquingKeysWith combine: (Value, Value) throws -> Value
    ) rethrows -> Self {
        var copy = self
        try copy.merge(other, uniquingKeysWith: combine)
        return copy
    }
}

extension OrderedDictionary {
    @inlinable
    public func filter(
        _ isIncluded: (Element) throws -> Bool
    ) rethrows -> Self {
        var result: OrderedDictionary = [:]
        for element in self where try isIncluded(element) {
            result._keys._appendNew(element.key)
            result._values.append(element.value)
        }
        return result
    }
}

extension OrderedDictionary {
    @inlinable
    public func mapValues<T>(
        _ transform: (Value) throws -> T
    ) rethrows -> OrderedDictionary<Key, T> {
        OrderedDictionary<Key, T>(
            _uniqueKeys: _keys,
            values: ContiguousArray(try _values.map(transform))
        )
    }

    @inlinable
    public func compactMapValues<T>(
        _ transform: (Value) throws -> T?
    ) rethrows -> OrderedDictionary<Key, T> {
        var result: OrderedDictionary<Key, T> = [:]
        for (key, value) in self {
            if let value = try transform(value) {
                result._keys._appendNew(key)
                result._values.append(value)
            }
        }
        return result
    }
}
