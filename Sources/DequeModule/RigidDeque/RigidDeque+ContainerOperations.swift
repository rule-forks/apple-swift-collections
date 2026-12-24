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

public import InternalCollectionsUtilities

extension RigidDeque where Element: ~Copyable {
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
    public func formIndex(
        _ index: inout Index,
        offsetBy n: inout Int,
        limitedBy limit: Index
    ) {
        index._advance(by: &n, limitedBy: limit)
    }

    @_alwaysEmitIntoClient
    @_lifetime(borrow self)
    public func nextSpan(after index: inout Int) -> Span<Element> {
        _checkValidIndex(index)
        let run = _handle.span(from: index)
        index += run.count
        return run
    }

    @_alwaysEmitIntoClient
    @_lifetime(borrow self)
    public func nextSpan(
        after index: inout Int,
        maxCount: Int,
        limitedBy limit: Int
    ) -> Span<Element> {
        _checkValidIndex(index)
        _checkValidIndex(limit)
        precondition(maxCount > 0, "maxCount must be positive")
        let run = _handle.span(from: index)
        let length = Swift.min(run.count, maxCount, limit >= index ? limit - index : run.count)
        index += length
        return run.extracting(first: length)
    }

    @_lifetime(&self)
    public mutating func nextMutableSpan(
        after index: inout Int
    ) -> MutableSpan<Element> {
        _checkValidIndex(index)
        let run = _handle.mutableSpan(from: index)
        index += run.count
        return run
    }

    @_lifetime(&self)
    public mutating func nextMutableSpan(
        after index: inout Int,
        maxCount: Int,
        limitedBy limit: Int
    ) -> MutableSpan<Element> {
        _checkValidIndex(index)
        _checkValidIndex(limit)
        precondition(maxCount > 0, "maxCount must be positive")
        let start = index
        let run = _handle.mutableSpan(from: start)
        let length = Swift.min(run.count, maxCount, limit >= start ? limit - start : run.count)
        index += length
        return run._consumingExtracting(first: length)
    }

    @_alwaysEmitIntoClient
    public func spanBoundary(before index: Index) -> (index: Index, distance: Int) {
        precondition(index >= 0 && index <= count, "Index out of bounds")
        let r = self._handle.spanBoundary(before: index)
        return (r.offset, r.distance)
    }

    @_alwaysEmitIntoClient
    public func spanBoundary(
        before index: Index,
        maxDistance: Int,
        limitedBy limit: Index
    ) -> (index: Index, distance: Int) {
        precondition(index >= 0 && index <= count, "Index out of bounds")
        precondition(limit >= 0 && limit <= count, "Index out of bounds")
        precondition(maxDistance > 0, "maxDistance must be positive")
        let r = self._handle.spanBoundary(before: index, maxDistance: maxDistance, limitedBy: limit)
        return (r.offset, r.distance)
    }

    @_alwaysEmitIntoClient
    @_lifetime(borrow self)
    public func previousSpan(before index: inout Int, maxCount: Int) -> Span<Element> {
        _checkValidIndex(index)
        precondition(maxCount > 0, "maxCount must be positive")
        let length = Swift.min(maxCount, _handle.spanBoundary(before: index).distance)
        index -= length
        return _handle.span(from: index).extracting(first: length)
    }
}
