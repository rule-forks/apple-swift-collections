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

public import Cardinal
public import Hash_Trie

extension TreeDictionary: Swift.Collection {
    @inlinable
    public var isEmpty: Bool {
        _trie.isEmpty
    }

    @inlinable
    public var count: Int {
        Int(clamping: _trie.count)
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
        Index(_stamp: _stamp, rank: rank, location: _trie._location(rank))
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
        let element = _trie._element(position._rank)
        return (element.key.base, element.value)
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
        return _index(_trie._rank(i._rank, offsetBy: distance))
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        precondition(_isValid(i), "Invalid index")
        precondition(_isValid(limit), "Invalid limit index")
        let rank = _trie._rank(i._rank, offsetBy: distance, limitedBy: limit._rank)
        return rank.map { _index($0) }
    }
}
