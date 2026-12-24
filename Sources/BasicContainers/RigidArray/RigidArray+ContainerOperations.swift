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
    @inline(__always)
    public var isEmpty: Bool { count == 0 }

    @inlinable
    @inline(__always)
    public var count: Int { _assumeNonNegative(Int(bitPattern: _buffer.count)) }
}

extension RigidArray where Element: ~Copyable {
    public typealias Index = Int

    @inlinable
    @inline(__always)
    public var startIndex: Int { 0 }

    @inlinable
    @inline(__always)
    public var endIndex: Int { count }

    @inlinable
    @inline(__always)
    public var indices: Range<Int> { unsafe Range(uncheckedBounds: (0, count)) }

    @_alwaysEmitIntoClient
    @_transparent
    package func _checkItemIndex(_ index: Int) {
        precondition(
            UInt(bitPattern: index) < UInt(bitPattern: self.count),
            "Index out of bounds"
        )
    }

    @_alwaysEmitIntoClient
    @_transparent
    package func _checkValidIndex(_ index: Int) {
        precondition(
            UInt(bitPattern: index) <= UInt(bitPattern: self.count),
            "Index out of bounds"
        )
    }

    @_alwaysEmitIntoClient
    @_transparent
    package func _checkValidBounds(_ subrange: Range<Int>) {
        precondition(
            subrange.lowerBound >= 0 && subrange.upperBound <= self.count,
            "Index range out of bounds"
        )
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable @inline(__always)
    @unsafe
    package func _ptr(to index: Int) -> UnsafePointer<Element> {
        _checkItemIndex(index)
        return _buffer.span.withUnsafeBufferPointer {
            unsafe $0.baseAddress.unsafelyUnwrapped + index
        }
    }

    @inlinable @inline(__always)
    @unsafe
    package mutating func _mutablePtr(
        to index: Int
    ) -> UnsafeMutablePointer<Element> {
        _checkItemIndex(index)
        var items = _buffer.mutableSpan()
        return items.withUnsafeMutableBufferPointer {
            unsafe $0.baseAddress.unsafelyUnwrapped + index
        }
    }

    @inlinable
    public subscript(position: Int) -> Element {
        @inline(__always)
        @_unsafeSelfDependentResult
        borrow {
            unsafe _ptr(to: position).pointee
        }
        @inline(__always)
        @_unsafeSelfDependentResult
        mutate {
            unsafe &_mutablePtr(to: position).pointee
        }
    }
}

extension RigidArray where Element: ~Copyable {
    @inlinable
    public mutating func swapAt(_ i: Int, _ j: Int) {
        _checkItemIndex(i)
        _checkItemIndex(j)
        _buffer.swap(at: Self._slot(i), with: Self._slot(j))
    }
}

extension RigidArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    public func index(after index: Int) -> Int { index + 1 }

    @_alwaysEmitIntoClient
    @inline(__always)
    public func index(before index: Int) -> Int { index - 1 }

    @_alwaysEmitIntoClient
    @inline(__always)
    public func formIndex(after index: inout Int) { index += 1 }

    @_alwaysEmitIntoClient
    @inline(__always)
    public func formIndex(before index: inout Int) { index -= 1 }

    @_alwaysEmitIntoClient
    @inline(__always)
    public func index(_ index: Int, offsetBy n: Int) -> Int {
        index + n
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public func distance(from start: Index, to end: Index) -> Int {
        end - start
    }

    @_alwaysEmitIntoClient
    public func formIndex(
        _ index: inout Index,
        offsetBy n: inout Int,
        limitedBy limit: Index
    ) {
        index._advance(by: &n, limitedBy: limit)
    }

    @inlinable
    @_lifetime(borrow self)
    public func nextSpan(
        after index: inout Int
    ) -> Span<Element> {
        self.span._nextSpan(after: &index)
    }

    @inlinable
    @_lifetime(borrow self)
    public func nextSpan(
        after index: inout Int,
        maxCount: Int,
        limitedBy limit: Index
    ) -> Span<Element> {
        self.span._nextSpan(after: &index, maxCount: maxCount, limitedBy: limit)
    }

    @inlinable
    @_lifetime(&self)
    public mutating func nextMutableSpan(
        after index: inout Int
    ) -> MutableSpan<Element> {
        _checkValidIndex(index)
        let start = index
        index = count
        return _mutableSpan(in: unsafe Range(uncheckedBounds: (start, count)))
    }

    @inlinable
    @_lifetime(&self)
    public mutating func nextMutableSpan(
        after index: inout Int,
        maxCount: Int,
        limitedBy limit: Int
    ) -> MutableSpan<Element> {
        _checkValidIndex(index)
        _checkValidIndex(limit)
        precondition(maxCount > 0, "maxCount must be positive")
        let end = index._clampedUp(
            towards: count,
            maxDistance: maxCount,
            limitedBy: limit
        )
        let start = index
        index = end
        return _mutableSpan(in: unsafe Range(uncheckedBounds: (start, end)))
    }

    @_alwaysEmitIntoClient
    public func spanBoundary(before index: Index) -> (index: Index, distance: Int) {
        precondition(index >= 0 && index <= count, "Index out of bounds")
        return (0, index)
    }

    @_alwaysEmitIntoClient
    public func spanBoundary(
        before index: Index,
        maxDistance: Int,
        limitedBy limit: Index
    ) -> (index: Index, distance: Int) {
        self.span._spanBoundary(
            before: index,
            maxDistance: maxDistance,
            limitedBy: limit
        )
    }

    @_alwaysEmitIntoClient
    @_lifetime(borrow self)
    public func previousSpan(
        before index: inout Int
    ) -> Span<Element> {
        _checkValidIndex(index)
        defer { index = 0 }
        return span.extracting(first: index)
    }

    @_alwaysEmitIntoClient
    @_lifetime(borrow self)
    public func previousSpan(
        before index: inout Int,
        maxCount: Int
    ) -> Span<Element> {
        _checkValidIndex(index)
        precondition(maxCount > 0, "maxCount must be positive")
        let start = index
        index = start &- Swift.min(maxCount, start)
        return span.extracting(index..<start)
    }

    @_alwaysEmitIntoClient
    @_lifetime(&self)
    public mutating func previousMutableSpan(
        before index: inout Int
    ) -> MutableSpan<Element> {
        _checkValidIndex(index)
        defer { index = 0 }
        return _mutableSpan(in: unsafe Range(uncheckedBounds: (0, index)))
    }
}
