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
public import Ordinal
public import Tagged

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

    @inlinable
    internal func _index(_ rank: Int) -> Index {
        Index(_stamp: _stamp, location: _trie.location(of: Tagged(Ordinal(UInt(rank)))))
    }

    @inlinable
    internal func _rank(_ i: Index) -> Int {
        Int(bitPattern: _trie.position(at: i._location))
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
        let element = _trie[location: position._location]
        return (element.key.base, element.value)
    }

    @inlinable
    public func formIndex(after i: inout Index) {
        precondition(_isValid(i), "Invalid index")
        precondition(!i._location.isEnd, "The end index has no successor")
        i._location = _trie.location(after: i._location)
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
