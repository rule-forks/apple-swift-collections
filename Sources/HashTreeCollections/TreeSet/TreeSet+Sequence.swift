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

public import Set_Persistent

extension TreeSet: Swift.Sequence {
    @frozen
    public struct Iterator: IteratorProtocol {
        @usableFromInline
        internal var _base: __SetPersistent<_Member<Element>>.Iterator

        @inlinable
        internal init(_base: __SetPersistent<_Member<Element>>.Iterator) {
            self._base = _base
        }

        @inlinable
        public mutating func next() -> Element? {
            _base.next()?.base
        }
    }

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(_base: _set.makeIterator())
    }

    @inlinable
    public func _customContainsEquatableElement(_ element: Element) -> Bool? {
        _set.contains(_Member(element))
    }
}

extension TreeSet.Iterator: Sendable where Element: Sendable {}
