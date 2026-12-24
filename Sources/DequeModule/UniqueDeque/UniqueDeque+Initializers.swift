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

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    public init() {
        _storage = .init(capacity: 0)
    }

    @_alwaysEmitIntoClient
    @_transparent
    public init(minimumCapacity: Int) {
        _storage = .init(capacity: minimumCapacity)
    }

    @inlinable @inline(__always)
    public init<E: Swift.Error>(
        capacity: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) {
        _storage = try .init(capacity: capacity, initializingWith: initializer)
    }
}

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    public init(consuming deque: consuming RigidDeque<Element>) {
        self._storage = deque
    }
}

extension UniqueDeque {
    @inlinable
    public init(repeating repeatedValue: Element, count: Int) {
        self._storage = .init(repeating: repeatedValue, count: count)
    }
}

extension UniqueDeque {
    @_alwaysEmitIntoClient
    @inline(__always)
    public init<S: Iterable & ~Copyable & ~Escapable>(
        capacity: Int? = nil,
        copying contents: borrowing S
    ) throws(S.Failure)
    where S.Element == Element {
        self.init(minimumCapacity: capacity ?? 0)
        try self._append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init(
        capacity: Int? = nil,
        copying contents: some Swift.Sequence<Element>
    ) {
        self.init(minimumCapacity: capacity ?? contents.underestimatedCount)
        self.append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init<S: Iterable & Swift.Sequence<Element>>(
        capacity: Int? = nil,
        copying contents: S
    ) throws(S.Failure)
    where S.Element == Element {
        self.init(minimumCapacity: capacity ?? contents.underestimatedCount)
        try self._append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init<S: Iterable & Swift.Collection<Element>>(
        capacity: Int? = nil,
        copying contents: S
    ) throws(S.Failure)
    where S.Element == Element {
        self.init(minimumCapacity: capacity ?? contents.count)
        try self._append(copying: contents)
    }
}
