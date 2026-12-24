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

public import Dictionary_Persistent

extension TreeDictionary: Swift.Sequence {
    public typealias Element = (key: Key, value: Value)

    @frozen
    public struct Iterator {
        @usableFromInline
        internal var _base: __DictionaryPersistent<_Member<Key>, Value>.Iterator

        @inlinable
        internal init(_base: __DictionaryPersistent<_Member<Key>, Value>.Iterator) {
            self._base = _base
        }
    }

    @inlinable
    public var underestimatedCount: Int {
        _dictionary.underestimatedCount
    }

    @inlinable
    public __consuming func makeIterator() -> Iterator {
        Iterator(_base: _dictionary.makeIterator())
    }
}

extension TreeDictionary.Iterator: Sendable where Key: Sendable, Value: Sendable {}

extension TreeDictionary.Iterator: IteratorProtocol {
    public typealias Element = (key: Key, value: Value)

    @inlinable
    public mutating func next() -> Element? {
        guard let element = _base.next() else { return nil }
        return (element.key.base, element.value)
    }
}
