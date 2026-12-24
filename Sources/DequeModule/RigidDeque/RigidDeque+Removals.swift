// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import InternalCollectionsUtilities

extension RigidDeque where Element: ~Copyable {
    @discardableResult
    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func remove(at index: inout Int) -> Element {
        remove(at: index)
    }

    @discardableResult
    @_alwaysEmitIntoClient
    public mutating func remove(at index: Int) -> Element {
        _checkItemIndex(index)
        return _handle.uncheckedRemove(at: index)
    }

    @_alwaysEmitIntoClient
    public mutating func removeAll() {
        _handle.uncheckedRemoveAll()
    }

    @discardableResult
    @_alwaysEmitIntoClient
    public mutating func removeFirst() -> Element {
        precondition(!isEmpty, "Cannot remove first element of an empty RigidDeque")
        return _handle.uncheckedRemoveFirst()
    }

    @_alwaysEmitIntoClient
    public mutating func _customRemoveLast() -> Element? {
        precondition(!isEmpty, "Cannot remove last element of an empty RigidDeque")
        return _handle.uncheckedRemoveLast()
    }

    @discardableResult
    @_alwaysEmitIntoClient
    public mutating func removeLast() -> Element {
        precondition(!isEmpty, "Cannot remove last element of an empty RigidDeque")
        return _handle.uncheckedRemoveLast()
    }

    @_alwaysEmitIntoClient
    public mutating func removeFirst(_ k: Int) {
        precondition(k >= 0, "Cannot remove a negative number of elements")
        precondition(k <= count, "Cannot remove more elements than there are in the container")
        _handle.uncheckedRemoveFirst(k)
    }

    @_alwaysEmitIntoClient
    public mutating func _customRemoveLast(_ n: Int) -> Bool {
        precondition(n >= 0, "Cannot remove a negative number of elements")
        precondition(n <= count, "Cannot remove more elements than there are in the container")
        _handle.uncheckedRemoveLast(n)
        return true
    }

    @_alwaysEmitIntoClient
    public mutating func removeLast(_ n: Int) {
        precondition(n >= 0, "Cannot remove a negative number of elements")
        precondition(n <= count, "Cannot remove more elements than there are in the container")
        _handle.uncheckedRemoveLast(n)
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func removeSubrange(_ bounds: Range<Int>) -> Int {
        precondition(
            bounds.lowerBound >= 0 && bounds.upperBound <= count,
            "Subrange out of bounds"
        )
        return _handle.uncheckedRemove(offsets: bounds)
    }
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    public mutating func popFirst() -> Element? {
        guard !isEmpty else { return nil }
        return _handle.uncheckedRemoveFirst()
    }

    @_alwaysEmitIntoClient
    public mutating func popLast() -> Element? {
        guard !isEmpty else { return nil }
        return _handle.uncheckedRemoveLast()
    }
}
