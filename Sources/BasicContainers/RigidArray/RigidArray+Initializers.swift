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
    public init() {
        self.init(capacity: 0)
    }

    @inlinable
    public init(capacity: Int) {
        precondition(capacity >= 0, "Array capacity must be nonnegative")
        self.init(_buffer: _Buffer(minimumCapacity: Self._total(capacity)))
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable
    public init<E: Swift.Error>(
        capacity: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) {
        self.init(capacity: capacity)
        try edit(initializer)
    }
}

extension RigidArray {
    public init(repeating repeatedValue: Element, count: Int) {
        self.init(capacity: count)
        append(addingCount: count) { target in
            target.append(repeating: repeatedValue, count: count)
        }
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable
    public init(consuming array: consuming UniqueArray<Element>) {
        self = array._storage
    }
}

extension RigidArray {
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
    public init<Source: Swift.Iterable & ~Copyable & ~Escapable>(
        capacity: Int,
        copying contents: borrowing Source
    ) throws(Source.Failure)
    where Source.Element == Element {
        self.init(capacity: capacity)
        try self.append(copying: contents)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public init<Source: Swift.Iterable & Swift.Sequence<Element>>(
        capacity: Int,
        copying contents: Source
    ) throws(Source.Failure)
    where Source.Element == Element {
        self.init(capacity: capacity)
        try self.append(copying: contents)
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
    public init(
        capacity: Int? = nil,
        copying span: Span<Element>
    ) {
        self.init(capacity: capacity ?? span.count)
        self.append(copying: span)
    }
}
