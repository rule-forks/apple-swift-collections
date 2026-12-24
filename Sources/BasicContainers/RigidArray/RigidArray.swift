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

@frozen
@safe
public struct RigidArray<Element: ~Copyable>: ~Copyable {

    @usableFromInline
    internal var _buffer: _Buffer

    @inlinable
    internal init(_buffer: consuming _Buffer) {
        self._buffer = _buffer
    }
}

extension RigidArray: Sendable where Element: Sendable & ~Copyable {}

extension RigidArray where Element: ~Copyable {
    @inlinable
    @inline(__always)
    internal static func _slot(_ offset: Int) -> Index::Index<Element> {
        Index::Index<Element>(_unchecked: Ordinal(UInt(bitPattern: offset)))
    }

    @inlinable
    @inline(__always)
    internal static func _total(_ count: Int) -> Index::Index<Element>.Count {
        Index::Index<Element>.Count(UInt(bitPattern: count))
    }

    @inlinable
    @inline(__always)
    internal static func _slots(_ offsets: Range<Int>) -> Range<Index::Index<Element>> {
        _slot(offsets.lowerBound)..<_slot(offsets.upperBound)
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable
    @_transparent
    public var capacity: Int { _assumeNonNegative(Int(bitPattern: _buffer.capacity)) }

    @inlinable
    @_transparent
    public var freeCapacity: Int { _assumeNonNegative(capacity &- count) }

    @inlinable
    @inline(__always)
    public var isFull: Bool { freeCapacity == 0 }
}

extension RigidArray where Element: ~Copyable {
    public var span: Span<Element> {
        @_lifetime(borrow self)
        @inlinable
        get { _buffer.span }
    }

    public var mutableSpan: MutableSpan<Element> {
        @_lifetime(&self)
        @inlinable
        mutating get { _buffer.mutableSpan() }
    }

    @inlinable
    @_lifetime(&self)
    internal mutating func _mutableSpan(in range: Range<Int>) -> MutableSpan<Element> {
        _buffer.mutableSpan()._consumingExtracting(range)
    }

    @inlinable
    @unsafe
    internal mutating func _items(in range: Range<Int>) -> UnsafeMutableBufferPointer<Element> {
        var items = _buffer.mutableSpan()
        return items.withUnsafeMutableBufferPointer { $0.extracting(range) }
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable
    public mutating func edit<E: Swift.Error, R: ~Copyable>(
        _ body: (inout OutputSpan<Element>) throws(E) -> R
    ) throws(E) -> R {
        try _buffer.edit(body)
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable
    public mutating func setCapacity(_ newCapacity: Int) {
        let newCapacity = Swift.max(newCapacity, count)
        guard newCapacity != capacity else { return }
        _buffer.reallocate(capacity: Self._total(newCapacity))
    }

    @inlinable
    public mutating func reserveCapacity(_ n: Int) {
        guard capacity < n else { return }
        setCapacity(n)
    }
}

extension RigidArray {
    @_alwaysEmitIntoClient
    public func clone() -> Self {
        clone(capacity: self.count)
    }

    @inlinable
    public func clone(capacity: Int) -> Self {
        precondition(capacity >= count, "RigidArray capacity overflow")
        return RigidArray(_buffer: _buffer.clone(capacity: Self._total(capacity)))
    }
}

extension RigidArray where Element: ~Copyable {
    @usableFromInline
    internal typealias _Buffer =
        Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Element>>.Linear.Bounded
}
