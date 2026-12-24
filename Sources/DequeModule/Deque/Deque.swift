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

public import Ownership

@frozen
public struct Deque<Element> {
    @usableFromInline
    internal var _storage: Ownership.Box<UniqueDeque<Element>>

    @inlinable
    internal init(_storage: consuming UniqueDeque<Element>) {
        self._storage = Ownership.Box(deque: _storage)
    }

    @inlinable
    public init(minimumCapacity: Int) {
        self.init(_storage: UniqueDeque(minimumCapacity: minimumCapacity))
    }
}

extension Deque: Sendable where Element: Sendable {}

extension Ownership.Box where Value: ~Copyable {
    @inlinable
    internal init<Element>(deque: consuming Value) where Value == UniqueDeque<Element> {
        self.init(deque, drain: { _ in }, clone: { $0._copy() })
    }
}

extension UniqueDeque {
    @inlinable
    internal func _copy() -> Self {
        Self(_storage: RigidDeque(_handle: _storage._handle.allocateCopy()))
    }
}

extension Deque {
    @inlinable
    internal mutating func _makeRoom(for newCount: Int) {
        if _storage.isUnique {
            _storage.value._ensureFreeCapacity(newCount)
        } else if _storage.value.freeCapacity >= newCount {
            _storage.unshare()
        } else {
            let capacity = _storage.value._grow(freeCapacity: newCount)
            self = Self(_storage: _storage.value.clone(capacity: capacity))
        }
    }
}
