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

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension TreeDictionary {

    @inlinable
    public var values: Values {
        Values(_base: self)
    }
}

extension TreeDictionary {
    @frozen
    public struct Values {
        @usableFromInline
        internal var _base: TreeDictionary

        @inlinable
        internal init(_base: TreeDictionary) {
            self._base = _base
        }
    }
}

extension TreeDictionary.Values: Sendable where Key: Sendable, Value: Sendable {}

#if !$Embedded
    extension TreeDictionary.Values: CustomStringConvertible {
        public var description: Swift::String {
            _arrayDescription(for: self)
        }
    }

    extension TreeDictionary.Values: CustomDebugStringConvertible {
        public var debugDescription: Swift::String {
            description
        }
    }
#endif

extension TreeDictionary.Values: Swift.Sequence {
    public typealias Element = Value

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(_base: _base.makeIterator())
    }
}

extension TreeDictionary.Values: Swift.Collection {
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
        _base[index].value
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
