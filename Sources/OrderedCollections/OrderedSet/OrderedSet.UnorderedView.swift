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
    import InternalCollectionsUtilities
#endif

extension OrderedSet {
    @frozen
    public struct UnorderedView {
        @usableFromInline
        internal var _base: OrderedSet

        @inlinable
        @inline(__always)
        internal init(_base: OrderedSet) {
            self._base = _base
        }
    }

    @inlinable
    @inline(__always)
    public init(_ view: UnorderedView) {
        self = view._base
    }

    @inlinable
    public var unordered: UnorderedView {
        @inline(__always)
        get {
            UnorderedView(_base: self)
        }
        @inline(__always)
        _modify {
            var view = UnorderedView(_base: self)
            self = OrderedSet()
            defer { self = view._base }
            yield &view
        }
    }
}

extension OrderedSet.UnorderedView: Sendable where Element: Sendable {}

#if !$Embedded
    extension OrderedSet.UnorderedView: CustomStringConvertible {
        public var description: String {
            _arrayDescription(for: _base)
        }
    }

    extension OrderedSet.UnorderedView: CustomDebugStringConvertible {
        public var debugDescription: String {
            description
        }
    }
#endif

#if !$Embedded
    extension OrderedSet.UnorderedView: CustomReflectable {
        public var customMirror: Mirror {
            Mirror(self, unlabeledChildren: _base._elements, displayStyle: .collection)
        }
    }
#endif

extension OrderedSet.UnorderedView: Equatable {
    @inlinable
    public static func == (left: Self, right: Self) -> Bool {
        if left._base._elements.identity == right._base._elements.identity {
            return true
        }
        guard left._base.count == right._base.count else { return false }

        for item in left._base {
            if !right._base.contains(item) { return false }
        }
        return true
    }
}

extension OrderedSet.UnorderedView: Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        let copy = hasher
        let seed = copy.finalize()

        var hash = 0
        for member in _base {
            hash ^= member._rawHashValue(seed: seed)
        }
        hasher.combine(hash)
    }
}

extension OrderedSet.UnorderedView: ExpressibleByArrayLiteral {
    @inlinable
    @inline(__always)
    public init(arrayLiteral elements: Element...) {
        _base = OrderedSet(elements)
    }
}

extension OrderedSet.UnorderedView: SetAlgebra {
    public typealias Element = OrderedSet.Element
}

extension OrderedSet.UnorderedView {
    @inlinable
    @inline(__always)
    public init() {
        _base = OrderedSet()
    }

    @inlinable
    @inline(__always)
    public init(_ elements: some Swift.Sequence<Element>) {
        _base = OrderedSet(elements)
    }

    @inlinable
    @inline(__always)
    public init(_ elements: Self) {
        self = elements
    }

    @inlinable
    @inline(__always)
    public init(_ elements: Set<Element>) {
        self._base = OrderedSet(elements)
    }

    @inlinable
    @inline(__always)
    public init<Value>(_ elements: Dictionary<Element, Value>.Keys) {
        self._base = OrderedSet(elements)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    @inline(__always)
    public func contains(_ element: Element) -> Bool {
        _base.contains(element)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public mutating func insert(
        _ newMember: __owned Element
    ) -> (inserted: Bool, memberAfterInsert: Element) {
        let (inserted, index) = _base.append(newMember)
        return (inserted, _base[index])
    }

    @inlinable
    public mutating func update(with newMember: __owned Element) -> Element? {
        let (inserted, index) = _base.append(newMember)
        if inserted { return nil }
        let old = _base._elements[index]
        _base._elements[index] = newMember
        return old
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    @inline(__always)
    @discardableResult
    public mutating func remove(_ member: Element) -> Element? {
        _base.remove(member)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    @inline(__always)
    public mutating func formUnion(_ other: __owned Self) {
        _base.formUnion(other._base)
    }

    @inlinable
    public __consuming func union(_ other: __owned Self) -> Self {
        _base.union(other._base).unordered
    }

    @inlinable
    public mutating func formUnion(_ other: __owned some Swift.Sequence<Element>) {
        _base.formUnion(other)
    }

    @inlinable
    public __consuming func union(
        _ other: __owned some Swift.Sequence<Element>
    ) -> Self {
        _base.union(other).unordered
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public __consuming func intersection(_ other: Self) -> Self {
        _base.intersection(other._base).unordered
    }

    @inlinable
    public mutating func formIntersection(_ other: Self) {
        _base.formIntersection(other._base)
    }

    @inlinable
    public __consuming func intersection(
        _ other: some Swift.Sequence<Element>
    ) -> Self {
        _base.intersection(other).unordered
    }

    @inlinable
    public mutating func formIntersection(
        _ other: some Swift.Sequence<Element>
    ) {
        _base.formIntersection(other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public __consuming func symmetricDifference(_ other: __owned Self) -> Self {
        _base.symmetricDifference(other._base).unordered
    }

    @inlinable
    public mutating func formSymmetricDifference(_ other: __owned Self) {
        _base.formSymmetricDifference(other._base)
    }

    @inlinable
    public __consuming func symmetricDifference(
        _ other: __owned some Swift.Sequence<Element>
    ) -> Self {
        _base.symmetricDifference(other).unordered
    }

    @inlinable
    public mutating func formSymmetricDifference(
        _ other: __owned some Swift.Sequence<Element>
    ) {
        _base.formSymmetricDifference(other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public __consuming func subtracting(_ other: Self) -> Self {
        _base.subtracting(other._base).unordered
    }

    @inlinable
    public mutating func subtract(_ other: Self) {
        _base.subtract(other._base)
    }

    @inlinable
    public __consuming func subtracting(_ other: some Swift.Sequence<Element>) -> Self {
        _base.subtracting(other).unordered
    }

    @inlinable
    public mutating func subtract(_ other: some Swift.Sequence<Element>) {
        _base.subtract(other)
    }
}

extension OrderedSet.UnorderedView {
    public func isEqualSet(to other: Self) -> Bool {
        self == other
    }

    public func isEqualSet(to other: some Swift.Sequence<Element>) -> Bool {
        self._base.isEqualSet(to: other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public func isSubset(of other: Self) -> Bool {
        _base.isSubset(of: other._base)
    }

    @inlinable
    public func isSubset(of other: Set<Element>) -> Bool {
        _base.isSubset(of: other)
    }

    @inlinable
    public func isSubset(of other: some Swift.Sequence<Element>) -> Bool {
        _base.isSubset(of: other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public func isSuperset(of other: Self) -> Bool {
        _base.isSuperset(of: other._base)
    }

    @inlinable
    public func isSuperset(of other: Set<Element>) -> Bool {
        _base.isSuperset(of: other)
    }

    @inlinable
    public func isSuperset(of other: some Swift.Sequence<Element>) -> Bool {
        _base.isSuperset(of: other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public func isStrictSubset(of other: Self) -> Bool {
        _base.isStrictSubset(of: other._base)
    }

    @inlinable
    public func isStrictSubset(of other: Set<Element>) -> Bool {
        _base.isStrictSubset(of: other)
    }

    @inlinable
    public func isStrictSubset(of other: some Swift.Sequence<Element>) -> Bool {
        _base.isStrictSubset(of: other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public func isStrictSuperset(of other: Self) -> Bool {
        _base.isStrictSuperset(of: other._base)
    }

    @inlinable
    public func isStrictSuperset(of other: Set<Element>) -> Bool {
        _base.isStrictSuperset(of: other)
    }

    @inlinable
    public func isStrictSuperset(of other: some Swift.Sequence<Element>) -> Bool {
        _base.isStrictSuperset(of: other)
    }
}

extension OrderedSet.UnorderedView {
    @inlinable
    public func isDisjoint(with other: Self) -> Bool {
        _base.isDisjoint(with: other._base)
    }

    @inlinable
    public func isDisjoint(with other: Set<Element>) -> Bool {
        _base.isDisjoint(with: other)
    }

    @inlinable
    public func isDisjoint(with other: some Swift.Sequence<Element>) -> Bool {
        _base.isDisjoint(with: other)
    }
}
