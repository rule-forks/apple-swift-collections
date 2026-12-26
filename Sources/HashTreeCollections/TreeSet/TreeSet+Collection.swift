// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2019 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Empty
public import Hash_Trie
public import Ordinal
public import Set_Persistent
public import Tagged

extension TreeSet: Swift.Collection {
    @inlinable
    public var isEmpty: Bool {
        _set.trie.isEmpty
    }

    @inlinable
    public var count: Int {
        Int(clamping: _set.trie.count)
    }

    @inlinable
    public var startIndex: Index {
        _index(0)
    }

    @inlinable
    public var endIndex: Index {
        _index(count)
    }

    @inlinable
    internal func _index(_ rank: Int) -> Index {
        Index(_stamp: _stamp, location: _set.trie.location(of: Tagged(Ordinal(UInt(rank)))))
    }

    @inlinable
    internal func _rank(_ i: Index) -> Int {
        Int(bitPattern: _set.trie.position(at: i._location))
    }

    @inlinable
    internal func _index(_ i: Index, offsetBy distance: Int) -> Index {
        let rank = _rank(i)
        precondition(distance >= -rank && distance <= count - rank, "Index offset out of bounds")
        return _index(rank + distance)
    }

    @inlinable
    internal func _isValid(_ i: Index) -> Bool {
        i._stamp == _stamp
    }

    @inlinable
    internal mutating func _invalidateIndices() {
        _stamp = _newStamp()
    }

    @inlinable
    public subscript(position: Index) -> Element {
        precondition(_isValid(position), "Invalid index")
        precondition(!position._location.isEnd, "Cannot get element at endIndex")
        return _set.trie[location: position._location].key.base
    }

    @inlinable
    public func formIndex(after i: inout Index) {
        precondition(_isValid(i), "Invalid index")
        precondition(!i._location.isEnd, "The end index has no successor")
        i._location = _set.trie.location(after: i._location)
    }

    @inlinable
    public func index(after i: Index) -> Index {
        var i = i
        formIndex(after: &i)
        return i
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        precondition(_isValid(start) && _isValid(end), "Invalid index")
        return _rank(end) - _rank(start)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        precondition(_isValid(i), "Invalid index")
        return _index(i, offsetBy: distance)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        precondition(_isValid(i), "Invalid index")
        precondition(_isValid(limit), "Invalid limit index")
        let rank = _rank(i)
        let bound = _rank(limit)
        let blocks =
            distance >= 0
            ? bound >= rank && distance > bound - rank
            : bound <= rank && distance < bound - rank
        return blocks ? nil : _index(i, offsetBy: distance)
    }
}

extension TreeSet {
    @inlinable
    public func _customIndexOfEquatableElement(_ element: Element) -> Index?? {
        .some(firstIndex(of: element))
    }

    @inlinable
    public func _customLastIndexOfEquatableElement(_ element: Element) -> Index?? {
        .some(firstIndex(of: element))
    }

    @inlinable
    public func firstIndex(of element: Element) -> Index? {
        _set.trie.location(key: _Member(element)).map { Index(_stamp: _stamp, location: $0) }
    }

    @inlinable
    public func lastIndex(of element: Element) -> Index? {
        firstIndex(of: element)
    }

    public func _failEarlyRangeCheck(_ index: Index, bounds: Range<Index>) {
        precondition(_isValid(index))
    }

    public func _failEarlyRangeCheck(_ index: Index, bounds: ClosedRange<Index>) {
        precondition(_isValid(index))
    }

    public func _failEarlyRangeCheck(_ range: Range<Index>, bounds: Range<Index>) {
        precondition(_isValid(range.lowerBound) && _isValid(range.upperBound))
    }
}
