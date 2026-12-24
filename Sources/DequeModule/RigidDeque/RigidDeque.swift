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

@frozen
public struct RigidDeque<Element: ~Copyable>: ~Copyable {
    @usableFromInline
    package typealias _UnsafeHandle = _UnsafeDequeHandle<Element>

    @usableFromInline
    package var _handle: _UnsafeHandle

    @inlinable
    internal init(_handle: consuming _UnsafeHandle) {
        self._handle = _handle
    }
}

extension RigidDeque: Sendable where Element: Sendable & ~Copyable {}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    public var capacity: Int { _handle.capacity }

    @_alwaysEmitIntoClient
    @_transparent
    public var freeCapacity: Int { _assumeNonNegative(capacity &- count) }

    @_alwaysEmitIntoClient
    @_transparent
    public var isFull: Bool { count == capacity }
}

extension RigidDeque where Element: ~Copyable {
    public typealias Index = Int

    @_alwaysEmitIntoClient
    @_transparent
    public var isEmpty: Bool { count == 0 }

    @_alwaysEmitIntoClient
    @_transparent
    public var count: Int { _handle.count }

    @_alwaysEmitIntoClient
    @_transparent
    public var startIndex: Int { 0 }

    @_alwaysEmitIntoClient
    @_transparent
    public var endIndex: Int { self.count }

    @inlinable
    @inline(__always)
    public var indices: Range<Int> { unsafe Range(uncheckedBounds: (0, count)) }

    @_alwaysEmitIntoClient
    @_transparent
    package func _checkItemIndex(_ index: Int) {
        precondition(
            UInt(bitPattern: index) < UInt(bitPattern: count),
            "Index out of bounds"
        )
    }

    @_alwaysEmitIntoClient
    @_transparent
    package func _checkValidIndex(_ index: Int) {
        precondition(
            UInt(bitPattern: index) <= UInt(bitPattern: count),
            "Index out of bounds"
        )
    }

    @_alwaysEmitIntoClient
    @_transparent
    package func _checkValidBounds(_ subrange: Range<Int>) {
        precondition(
            subrange.lowerBound >= 0 && subrange.upperBound <= count,
            "Index range out of bounds"
        )
    }

    @_alwaysEmitIntoClient
    public subscript(position: Int) -> Element {
        @inline(__always)
        @_transparent
        @_unsafeSelfDependentResult
        borrow {
            _checkItemIndex(position)
            return unsafe _handle._pointer(at: position).pointee
        }
        @inline(__always)
        @_transparent
        @_unsafeSelfDependentResult
        mutate {
            _checkItemIndex(position)
            return unsafe &_handle._pointer(at: position).pointee
        }
    }
}

extension RigidDeque where Element: ~Copyable {
    @inlinable
    public mutating func swapAt(_ i: Int, _ j: Int) {
        _checkItemIndex(i)
        _checkItemIndex(j)
        _handle.uncheckedSwapAt(i, j)
    }
}

extension RigidDeque where Element: ~Copyable {
    @inlinable
    public mutating func setCapacity(_ newCapacity: Int) {
        _handle.reallocate(capacity: newCapacity)
    }

    @inlinable
    public mutating func reserveCapacity(_ n: Int) {
        guard capacity < n else { return }
        setCapacity(n)
    }
}

extension RigidDeque {
    @_alwaysEmitIntoClient
    public func clone() -> Self {
        RigidDeque(_handle: _handle.allocateCopy(capacity: count))
    }

    @_alwaysEmitIntoClient
    public func clone(capacity: Int) -> Self {
        RigidDeque(_handle: _handle.allocateCopy(capacity: capacity))
    }
}
