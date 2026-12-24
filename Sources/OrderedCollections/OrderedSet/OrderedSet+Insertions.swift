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

extension OrderedSet {
    @inlinable
    internal mutating func _appendNew(_ item: Element) {
        assert(!contains(item), "Duplicate item")
        _elements.append(item)
        if _elements.count > _capacity { _resize() }
    }

    @inlinable
    internal mutating func _appendNew(_ item: Element, in bucket: _Bucket) {
        _elements.append(item)
        if _elements.count > _capacity { _resize() }
    }

    @inlinable
    @discardableResult
    internal mutating func _append(
        _ item: Element
    ) -> (inserted: Bool, index: Int) {
        let (index, bucket) = _find(item)
        if let index { return (false, index) }
        _appendNew(item, in: bucket)
        return (true, _elements.index(before: _elements.endIndex))
    }

    @inlinable
    @inline(__always)
    @discardableResult
    public mutating func append(_ item: Element) -> (inserted: Bool, index: Int) {
        let result = _append(item)
        _checkInvariants()
        return result
    }

    @inlinable
    public mutating func append(
        contentsOf elements: some Swift.Sequence<Element>
    ) {
        for item in elements {
            _append(item)
        }
        _checkInvariants()
    }
}

extension OrderedSet {
    @inlinable
    internal mutating func _insertNew(
        _ item: Element,
        at index: Int,
        in bucket: _Bucket
    ) {
        let isFull = _elements.count >= _capacity
        _elements.insert(item, at: index)
        if isFull { _resize() }
        _checkInvariants()
    }

    @inlinable
    @discardableResult
    public mutating func insert(
        _ item: Element,
        at index: Int
    ) -> (inserted: Bool, index: Int) {
        let (existing, bucket) = _find(item)
        if let existing { return (false, existing) }
        _insertNew(item, at: index, in: bucket)
        return (true, index)
    }
}

extension OrderedSet {
    @inlinable
    @discardableResult
    public mutating func update(_ item: Element, at index: Int) -> Element {
        let old = _elements[index]
        precondition(
            item == old,
            "The replacement item must compare equal to the original"
        )
        _elements[index] = item
        return old
    }
}

extension OrderedSet {
    @inlinable
    @discardableResult
    internal mutating func _replaceNew(
        at index: Int,
        with item: Element,
        in bucket: _Bucket
    ) -> Element {
        _appendNew(item, in: bucket)
        swapAt(index, count - 1)
        return removeLast()
    }

    @inlinable
    @discardableResult
    public mutating func replace(at index: Int, with item: Element) -> Element {
        precondition(index >= 0 && index < count, "Index out of bounds")
        defer { _checkInvariants() }
        let (existing, bucket) = _find(item)

        if existing == index {
            return update(item, at: index)
        }

        precondition(existing == nil, "Duplicate element")
        return _replaceNew(at: index, with: item, in: bucket)
    }
}

extension OrderedSet {
    @inlinable
    @discardableResult
    public mutating func updateOrAppend(_ item: Element) -> Element? {
        let (inserted, index) = _append(item)
        if inserted { return nil }
        let old = _elements[index]
        _elements[index] = item
        _checkInvariants()
        return old
    }

    @inlinable
    @discardableResult
    public mutating func updateOrInsert(
        _ item: Element,
        at index: Int
    ) -> (originalMember: Element?, index: Int) {
        let (existing, bucket) = _find(item)
        if let existing {
            let old = _elements[existing]
            _elements[existing] = item
            return (old, existing)
        }
        _insertNew(item, at: index, in: bucket)
        return (nil, index)
    }
}
