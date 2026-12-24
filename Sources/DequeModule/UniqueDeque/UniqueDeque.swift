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
public struct UniqueDeque<Element: ~Copyable>: ~Copyable {
    @usableFromInline
    package var _storage: RigidDeque<Element>

    @_alwaysEmitIntoClient
    @inline(__always)
    package init(_storage: consuming RigidDeque<Element>) {
        self._storage = _storage
    }
}

extension UniqueDeque: Sendable where Element: Sendable & ~Copyable {}

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    public var capacity: Int { _assumeNonNegative(_storage.capacity) }

    @_alwaysEmitIntoClient
    @_transparent
    public var freeCapacity: Int { _assumeNonNegative(_storage.freeCapacity) }

    @_alwaysEmitIntoClient
    @_transparent
    public var _isFull: Bool { _storage.isFull }
}

extension UniqueDeque where Element: ~Copyable {
    public typealias Index = Int

    @_alwaysEmitIntoClient
    @_transparent
    public var isEmpty: Bool { _storage.isEmpty }

    @_alwaysEmitIntoClient
    @_transparent
    public var count: Int { _storage.count }

    @_alwaysEmitIntoClient
    @_transparent
    public var startIndex: Int { _storage.startIndex }

    @_alwaysEmitIntoClient
    @_transparent
    public var endIndex: Int { _storage.endIndex }

    @inlinable
    @inline(__always)
    public var indices: Range<Int> { unsafe Range(uncheckedBounds: (0, count)) }

    @_alwaysEmitIntoClient
    public subscript(position: Int) -> Element {
        @inline(__always)
        @_transparent
        borrow {
            _storage[position]
        }
        @inline(__always)
        @_transparent
        @_unsafeSelfDependentResult
        mutate {
            &_storage[position]
        }
    }
}

extension UniqueDeque where Element: ~Copyable {
    @_transparent
    public mutating func swapAt(_ i: Int, _ j: Int) {
        _storage.swapAt(i, j)
    }
}

@_alwaysEmitIntoClient
@_transparent
internal func _growUniqueDequeCapacity(_ capacity: Int) -> Int {
    let c = (3 &* UInt(bitPattern: capacity) &+ 1) / 2
    return Int(bitPattern: c)
}

extension UniqueDeque where Element: ~Copyable {
    @inlinable
    public mutating func setCapacity(_ newCapacity: Int) {
        _storage.setCapacity(newCapacity)
    }

    @inlinable
    public mutating func reserveCapacity(_ n: Int) {
        _storage.reserveCapacity(n)
    }

    @_alwaysEmitIntoClient
    @_transparent
    package mutating func _ensureFreeCapacity(_ freeCapacity: Int) {
        guard _storage.freeCapacity < freeCapacity else { return }
        _ensureFreeCapacitySlow(freeCapacity)
    }

    @_alwaysEmitIntoClient
    @_transparent
    internal func _grow(freeCapacity: Int) -> Int {
        Swift.max(
            count + freeCapacity,
            _growUniqueDequeCapacity(capacity)
        )
    }

    @inlinable
    internal mutating func _ensureFreeCapacitySlow(_ freeCapacity: Int) {
        let newCapacity = _grow(freeCapacity: freeCapacity)
        setCapacity(newCapacity)
    }
}

extension UniqueDeque {
    @_alwaysEmitIntoClient
    public func clone() -> Self {
        UniqueDeque(_storage: _storage.clone())
    }

    @_alwaysEmitIntoClient
    public func clone(capacity: Int) -> Self {
        UniqueDeque(_storage: _storage.clone(capacity: capacity))
    }
}
