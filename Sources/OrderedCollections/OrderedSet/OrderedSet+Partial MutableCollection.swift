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

// The parts of MutableCollection that OrderedSet is able to implement.

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension OrderedSet {
    @inlinable
    public mutating func swapAt(_ i: Int, _ j: Int) {
        guard i != j else { return }
        _elements.swapAt(i, j)
        _checkInvariants()
    }

    @inlinable
    public mutating func partition(
        by belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Int {
        try _partition(by: belongsInSecondPartition, callback: { _, _ in })
    }
}

extension OrderedSet {
    @inlinable
    public mutating func _partition(
        by belongsInSecondPartition: (Element) throws -> Bool,
        callback: (Int, Int) -> Void
    ) rethrows -> Int {
        var low = startIndex
        var high = endIndex
        while true {
            while true {
                if low == high { return low }
                if try belongsInSecondPartition(_elements[low]) { break }
                low += 1
            }
            while true {
                high -= 1
                if low == high { return low }
                if try !belongsInSecondPartition(_elements[high]) { break }
            }
            _elements.swapAt(low, high)
            callback(low, high)
            low += 1
        }
    }
}

extension OrderedSet {
    @inlinable
    public mutating func sort(
        by areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows {
        defer { _checkInvariants() }
        try _elements.sort(by: areInIncreasingOrder)
    }
}

extension OrderedSet where Element: Comparable {
    @inlinable
    public mutating func sort() {
        defer { _checkInvariants() }
        _elements.sort()
    }
}

extension OrderedSet {
    @inlinable
    public mutating func shuffle() {
        var generator = SystemRandomNumberGenerator()
        shuffle(using: &generator)
    }

    @inlinable
    public mutating func shuffle(
        using generator: inout some RandomNumberGenerator
    ) {
        _elements.shuffle(using: &generator)
        _checkInvariants()
    }
}

extension OrderedSet {
    @inlinable
    public mutating func reverse() {
        _elements.reverse()
        _checkInvariants()
    }
}

extension OrderedSet {

    @inlinable
    internal mutating func _halfStablePartition<Value>(
        values: UnsafeMutableBufferPointer<Value>,
        by belongsInSecondPartition: ((key: Element, value: Value)) throws -> Bool
    ) rethrows -> Int {
        precondition(self.count == values.count)
        var i = 0
        while i < _elements.count, try !belongsInSecondPartition(unsafe (_elements[i], values[i])) {
            i += 1
        }
        guard i < self.count else { return self.count }

        for j in i + 1..<_elements.count {
            guard try !belongsInSecondPartition(unsafe (_elements[j], values[j])) else {
                continue
            }
            _elements.swapAt(i, j)
            unsafe values.swapAt(i, j)
            i += 1
        }
        return i
    }

    @inlinable
    internal mutating func _partition<Value>(
        values: UnsafeMutableBufferPointer<Value>,
        by belongsInSecondPartition: ((key: Element, value: Value)) throws -> Bool
    ) rethrows -> Int {
        assert(_elements.count == values.count)
        var low = 0
        var high = _elements.count

        while true {

            while true {
                if low == high { return low }
                if try belongsInSecondPartition(unsafe (_elements[low], values[low])) { break }
                low += 1
            }

            while true {
                high -= 1
                if low == high { return low }
                if try !belongsInSecondPartition(unsafe (_elements[high], values[high])) { break }
            }

            _elements.swapAt(low, high)
            unsafe values.swapAt(low, high)
            low += 1
        }
    }
}
