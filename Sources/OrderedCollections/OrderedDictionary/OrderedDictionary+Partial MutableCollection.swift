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

extension OrderedDictionary {
    @inlinable
    public mutating func swapAt(_ i: Int, _ j: Int) {
        _keys.swapAt(i, j)
        _values.swapAt(i, j)
    }

    @inlinable
    @discardableResult
    public mutating func replaceElement(
        at index: Int,
        withKey key: Key,
        value: Value
    ) -> Element {
        precondition(index >= 0 && index < count, "Index out of range")

        let (existingIndex, bucket) = _keys._find(key)

        if existingIndex == index {
            let oldKey = _keys.update(key, at: index)
            let oldValue = exchange(&_values[index], with: value)
            _checkInvariants()
            return (oldKey, oldValue)
        }

        precondition(existingIndex == nil, "Duplicate key: '\(key)'")

        let oldKey = _keys._replaceNew(at: index, with: key, in: bucket)
        let oldValue = exchange(&_values[index], with: value)

        _checkInvariants()
        return (oldKey, oldValue)
    }

    @inlinable
    public mutating func partition(
        by belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Int {
        let pivot = try _values.withUnsafeMutableBufferPointer { values in
            unsafe try _keys._partition(values: values, by: belongsInSecondPartition)
        }
        _checkInvariants()
        return pivot
    }
}

extension OrderedDictionary {
    @inlinable
    public mutating func sort(
        by areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows {
        let temp = try self.sorted(by: areInIncreasingOrder)
        precondition(temp.count == self.count)
        temp.withUnsafeBufferPointer { source in
            unsafe _keys = OrderedSet(uncheckedUniqueElements: source.lazy.map { $0.key })
            unsafe _values = ContiguousArray(source.lazy.map { $0.value })
        }
        _checkInvariants()
    }
}

extension OrderedDictionary where Key: Comparable {
    @inlinable
    public mutating func sort() {
        sort { $0.key < $1.key }
    }
}

extension OrderedDictionary {
    @inlinable
    public mutating func shuffle() {
        var generator = SystemRandomNumberGenerator()
        shuffle(using: &generator)
    }

    @inlinable
    public mutating func shuffle(
        using generator: inout some RandomNumberGenerator
    ) {
        guard count > 1 else { return }
        var keys = self._keys.elements
        var values = self._values
        self = [:]
        var amount = keys.count
        var current = 0
        while amount > 1 {
            let random = Int.random(in: 0..<amount, using: &generator)
            amount -= 1
            keys.swapAt(current, current + random)
            values.swapAt(current, current + random)
            current += 1
        }
        self = OrderedDictionary(uncheckedUniqueKeys: keys, values: values)
    }
}

extension OrderedDictionary {
    @inlinable
    public mutating func reverse() {
        _keys.reverse()
        _values.reverse()
    }
}
