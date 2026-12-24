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

public import Hash_Trie
public import Set_Persistent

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

    @usableFromInline
    internal func _index(_ rank: Int) -> Index {
        Index(_stamp: _stamp, rank: rank, location: _set.trie._location(rank))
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
        precondition(position._rank < count, "Cannot get element at endIndex")
        return _set.trie._element(position._rank).key.base
    }

    @inlinable
    public func formIndex(after i: inout Index) {
        precondition(_isValid(i), "Invalid index")
        precondition(i._rank < count, "The end index has no successor")
        i = _index(i._rank + 1)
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
        return end._rank - start._rank
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        precondition(_isValid(i), "Invalid index")
        return _index(_set.trie._rank(i._rank, offsetBy: distance))
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        precondition(_isValid(i), "Invalid index")
        precondition(_isValid(limit), "Invalid limit index")
        let rank = _set.trie._rank(i._rank, offsetBy: distance, limitedBy: limit._rank)
        return rank.map { _index($0) }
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
        _set.trie._rank(of: _Member(element)).map { _index($0) }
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
