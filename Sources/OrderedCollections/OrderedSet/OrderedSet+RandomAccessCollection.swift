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

#if !COLLECTIONS_SINGLE_MODULE
    public import InternalCollectionsUtilities
#endif

extension OrderedSet: Swift.Sequence {
    public typealias Iterator = IndexingIterator<Self>

    @inlinable
    public func _customContainsEquatableElement(_ element: Element) -> Bool? {
        _find(element).index != nil
    }

    @inlinable
    public __consuming func _copyToContiguousArray() -> ContiguousArray<Element> {
        _elements._copyToContiguousArray()
    }

    @inlinable
    public __consuming func _copyContents(
        initializing ptr: UnsafeMutableBufferPointer<Element>
    ) -> (Iterator, UnsafeMutableBufferPointer<Element>.Index) {
        guard !isEmpty else { return (makeIterator(), 0) }
        let copied: Int = unsafe _elements.withUnsafeBufferPointer { buffer in
            guard let p = ptr.baseAddress else {
                preconditionFailure("Attempt to copy contents into nil buffer pointer")
            }
            let c = Swift.min(buffer.count, ptr.count)
            unsafe p.initialize(from: buffer.baseAddress!, count: c)
            return c
        }
        return (Iterator(_elements: self, _position: copied), copied)
    }

    @inlinable
    public func withContiguousStorageIfAvailable<R>(
        _ body: (UnsafeBufferPointer<Element>) throws -> R
    ) rethrows -> R? {
        try unsafe _elements.withContiguousStorageIfAvailable(body)
    }
}

extension OrderedSet: RandomAccessCollection {
    public typealias Index = Int

    public typealias Indices = Range<Int>

    @inlinable
    @inline(__always)
    public var startIndex: Int { _elements.startIndex }

    @inlinable
    @inline(__always)
    public var endIndex: Int { _elements.endIndex }

    @inlinable
    @inline(__always)
    public var indices: Indices { _elements.indices }

    @inlinable
    @inline(__always)
    public func index(after i: Int) -> Int { i + 1 }

    @inlinable
    @inline(__always)
    public func index(before i: Int) -> Int { i - 1 }

    @inlinable
    @inline(__always)
    public func formIndex(after i: inout Int) { i += 1 }

    @inlinable
    @inline(__always)
    public func formIndex(before i: inout Int) { i -= 1 }

    @inlinable
    @inline(__always)
    public func index(_ i: Int, offsetBy distance: Int) -> Int {
        i + distance
    }

    @inlinable
    @inline(__always)
    public func index(
        _ i: Int,
        offsetBy distance: Int,
        limitedBy limit: Int
    ) -> Int? {
        _elements.index(i, offsetBy: distance, limitedBy: limit)
    }

    @inlinable
    @inline(__always)
    public func distance(from start: Int, to end: Int) -> Int {
        end - start
    }

    @inlinable
    @inline(__always)
    public subscript(position: Int) -> Element {
        _elements[position]
    }

    @inlinable
    public subscript(bounds: Range<Int>) -> SubSequence {
        _failEarlyRangeCheck(bounds, bounds: startIndex..<endIndex)
        return SubSequence(_base: self, bounds: bounds)
    }

    @inlinable
    @inline(__always)
    public var isEmpty: Bool { _elements.isEmpty }

    @inlinable
    @inline(__always)
    public var count: Int { _elements.count }

    @inlinable
    public func _customIndexOfEquatableElement(_ element: Element) -> Int?? {
        return .some(_elements.position(of: element))
    }

    @inlinable
    @inline(__always)
    public func _customLastIndexOfEquatableElement(_ element: Element) -> Int?? {
        _customIndexOfEquatableElement(element)
    }

    @inlinable
    @inline(__always)
    public func _failEarlyRangeCheck(_ index: Int, bounds: Range<Int>) {
        _elements._failEarlyRangeCheck(index, bounds: bounds)
    }

    @inlinable
    @inline(__always)
    public func _failEarlyRangeCheck(_ index: Int, bounds: ClosedRange<Int>) {
        _elements._failEarlyRangeCheck(index, bounds: bounds)
    }

    @inlinable
    @inline(__always)
    public func _failEarlyRangeCheck(_ range: Range<Int>, bounds: Range<Int>) {
        _elements._failEarlyRangeCheck(range, bounds: bounds)
    }
}

extension OrderedSet: _UniqueCollection {}
