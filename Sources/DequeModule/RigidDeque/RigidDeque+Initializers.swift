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

extension RigidDeque where Element: ~Copyable {
    @inlinable
    public init() {
        self.init(_handle: _UnsafeHandle(capacity: 0))
    }

    @_alwaysEmitIntoClient
    public init(capacity: Int) {
        self.init(_handle: _UnsafeHandle(capacity: capacity))
    }

    @inlinable @inline(__always)
    public init<E: Swift.Error>(
        capacity: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) {
        self.init(_handle: _UnsafeHandle(capacity: capacity))
        try self.append(addingCount: capacity, initializingWith: initializer)
    }
}

extension RigidDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    public init(consuming deque: consuming UniqueDeque<Element>) {
        self = deque._storage
    }
}

extension RigidDeque {
    @inlinable
    public init(repeating repeatedValue: Element, count: Int) {
        self.init(capacity: count)
        append(addingCount: count) { target in
            target.append(repeating: repeatedValue, count: target.freeCapacity)
        }
    }
}

extension RigidDeque {
    @_alwaysEmitIntoClient
    @inline(__always)
    public init<S: Iterable & ~Copyable & ~Escapable>(
        capacity: Int,
        copying contents: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        self.init(capacity: capacity)
        try self._append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init(
        capacity: Int,
        copying contents: some Swift.Sequence<Element>
    ) {
        self.init(capacity: capacity)
        self.append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init(
        capacity: Int? = nil,
        copying contents: some Swift.Collection<Element>
    ) {
        self.init(capacity: capacity ?? contents.count)
        self.append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init<S: Iterable & Swift.Sequence<Element>>(
        capacity: Int,
        copying contents: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        self.init(capacity: capacity)
        try self._append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init<S: Iterable & Swift.Collection<Element>>(
        capacity: Int? = nil,
        copying contents: S
    ) throws(S.Failure)
    where S.Element == Element {
        self.init(capacity: capacity ?? contents.count)
        try self._append(copying: contents)
    }
}
