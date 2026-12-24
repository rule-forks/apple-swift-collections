// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2024 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import Buffer
import Buffer_Linear
import Cardinal
import Index
import InternalCollectionsUtilities
import Memory
import Ordinal
import Storage
import Tagged

extension RigidArray where Element: ~Copyable {
    @inlinable
    public mutating func removeAll() {
        _buffer.removeAll()
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    @discardableResult
    public mutating func remove(at index: inout Int) -> Element {
        remove(at: index)
    }

    @inlinable
    @discardableResult
    public mutating func remove(at index: Int) -> Element {
        _checkItemIndex(index)
        return _buffer.remove(at: Self._slot(index))
    }

    @inlinable
    @discardableResult
    public mutating func removeLast() -> Element {
        precondition(!isEmpty, "Cannot remove last element from an empty array")
        return _buffer.remove(from: .back)
    }

    @inlinable
    public mutating func removeLast(_ k: Int) {
        precondition(
            k >= 0 && k <= self.count,
            "Count of elements to remove is out of bounds"
        )
        _buffer.truncate(to: Self._total(count - k))
    }

    @inlinable
    @discardableResult
    public mutating func removeSubrange(_ bounds: Range<Int>) -> Int {
        _checkValidBounds(bounds)
        _buffer.remove(range: Self._slots(bounds))
        return bounds.lowerBound
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func removeSubrange(_ bounds: some RangeExpression<Int>) -> Int {
        removeSubrange(bounds.relative(to: indices))
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    public mutating func popLast() -> Element? {
        if isEmpty { return nil }
        return removeLast()
    }
}
