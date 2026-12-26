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
#if !COLLECTIONS_SINGLE_MODULE
    public import InternalCollectionsUtilities
#endif

extension TreeDictionary {
    @frozen
    public struct Keys {
        @usableFromInline
        internal var _base: TreeDictionary

        @inlinable
        internal init(_base: TreeDictionary) {
            self._base = _base
        }
    }

    @inlinable
    public var keys: Keys {
        Keys(_base: self)
    }
}

extension TreeDictionary.Keys: Sendable where Key: Sendable, Value: Sendable {}

#if !$Embedded
    extension TreeDictionary.Keys: CustomStringConvertible {
        public var description: Swift::String {
            _arrayDescription(for: self)
        }
    }

    extension TreeDictionary.Keys: CustomDebugStringConvertible {
        public var debugDescription: Swift::String {
            description
        }
    }
#endif

extension TreeDictionary.Keys: Swift.Sequence {
    public typealias Element = Key

    @frozen
    public struct Iterator: IteratorProtocol {
        public typealias Element = Key

        @usableFromInline
        internal var _base: TreeDictionary.Iterator

        @inlinable
        internal init(_base: TreeDictionary.Iterator) {
            self._base = _base
        }

        @inlinable
        public mutating func next() -> Element? {
            _base.next()?.key
        }
    }

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(_base: _base.makeIterator())
    }
}

extension TreeDictionary.Keys.Iterator: Sendable where Key: Sendable, Value: Sendable {}

extension TreeDictionary.Keys: Swift.Collection {
    public typealias Index = TreeDictionary.Index

    @inlinable
    public var isEmpty: Bool { _base.isEmpty }

    @inlinable
    public var count: Int { _base.count }

    @inlinable
    public var startIndex: Index { _base.startIndex }

    @inlinable
    public var endIndex: Index { _base.endIndex }

    @inlinable
    public subscript(index: Index) -> Element {
        _base[index].key
    }

    @inlinable
    public func formIndex(after i: inout Index) {
        _base.formIndex(after: &i)
    }

    @inlinable
    public func index(after i: Index) -> Index {
        _base.index(after: i)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        _base.index(i, offsetBy: distance)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        _base.index(i, offsetBy: distance, limitedBy: limit)
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        _base.distance(from: start, to: end)
    }
}

extension TreeDictionary.Keys: _UniqueCollection {}

extension TreeDictionary.Keys {
    @inlinable
    public func _customContainsEquatableElement(_ element: Element) -> Bool? {
        contains(element)
    }

    @inlinable
    public func contains(_ element: Element) -> Bool {
        _base._trie.contains(key: _Member(element))
    }

    public func intersection<Value2>(_ other: TreeDictionary<Key, Value2>.Keys) -> Self {
        _keeping { other.contains($0) }
    }

    public func intersection(_ other: TreeSet<Key>) -> TreeDictionary.Keys {
        _keeping { other.contains($0) }
    }

    public func subtracting<Value2>(_ other: TreeDictionary<Key, Value2>.Keys) -> TreeDictionary.Keys {
        _keeping { !other.contains($0) }
    }

    public func subtracting(_ other: TreeSet<Key>) -> TreeDictionary.Keys {
        _keeping { !other.contains($0) }
    }

    private func _keeping(_ isIncluded: (Key) -> Bool) -> Self {
        _base.filter { isIncluded($0.key) }.keys
    }
}

extension TreeDictionary.Keys: Equatable {
    @inlinable
    public static func == (left: Self, right: Self) -> Bool {
        left.count == right.count && left._base._trie.algebra.isSubset(of: right._base._trie)
    }
}

extension TreeDictionary.Keys: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        let copy = hasher
        let seed = copy.finalize()

        var hash = 0
        for member in self {
            hash ^= member._rawHashValue(seed: seed)
        }
        hasher.combine(hash)
    }
}
