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
#if !COLLECTIONS_SINGLE_MODULE
    public import InternalCollectionsUtilities
#endif

extension TreeSet: SetAlgebra {
    @inlinable
    public func contains(_ item: Element) -> Bool {
        _set.contains(_Member(item))
    }

    @discardableResult
    @inlinable
    public mutating func insert(_ newMember: __owned Element) -> (inserted: Bool, memberAfterInsert: Element) {
        let member = _Member(newMember)
        if let held = _set.trie.entry(key: member) {
            return (false, held.key.base)
        }
        _invalidateIndices()
        _set.insert(member)
        return (true, newMember)
    }

    @discardableResult
    @inlinable
    public mutating func remove(_ member: Element) -> Element? {
        guard let held = _set.remove(_Member(member)) else { return nil }
        _invalidateIndices()
        return held.base
    }

    @discardableResult
    @inlinable
    public mutating func update(with newMember: __owned Element) -> Element? {
        _invalidateIndices()
        let member = _Member(newMember)
        if let old = _set.trie.exchange(key: member) {
            return old.base
        }
        _set.insert(member)
        return nil
    }
}

extension TreeSet {
    @inlinable
    internal func _taking(_ result: __SetPersistent<_Member<Element>>) -> TreeSet {
        Int(clamping: result.count) == count ? self : TreeSet(_set: result)
    }
}

extension TreeSet {
    @inlinable
    public mutating func formIntersection(_ other: TreeSet) {
        self = intersection(other)
    }

    @inlinable
    public mutating func formIntersection<Value>(_ other: TreeDictionary<Element, Value>.Keys) {
        self = intersection(other)
    }

    @inlinable
    public mutating func formIntersection(_ other: some Swift.Sequence<Element>) {
        self = intersection(other)
    }
}

extension TreeSet {
    @inlinable
    public mutating func formSymmetricDifference(_ other: __owned TreeSet) {
        self = symmetricDifference(other)
    }

    @inlinable
    public mutating func formSymmetricDifference<Value>(_ other: __owned TreeDictionary<Element, Value>.Keys) {
        self = symmetricDifference(other)
    }

    @inlinable
    public mutating func formSymmetricDifference(_ other: __owned some Swift.Sequence<Element>) {
        self = symmetricDifference(other)
    }
}

extension TreeSet {
    @inlinable
    public mutating func formUnion(_ other: __owned TreeSet) {
        self = union(other)
    }

    @inlinable
    public mutating func formUnion<Value>(_ other: __owned TreeDictionary<Element, Value>.Keys) {
        self = union(other)
    }

    @inlinable
    public mutating func formUnion(_ other: __owned some Swift.Sequence<Element>) {
        self = union(other)
    }
}

extension TreeSet {
    @inlinable
    public mutating func subtract(_ other: TreeSet) {
        self = subtracting(other)
    }

    @inlinable
    public mutating func subtract<Value>(_ other: TreeDictionary<Element, Value>.Keys) {
        self = subtracting(other)
    }

    @inlinable
    public mutating func subtract(_ other: some Swift.Sequence<Element>) {
        self = subtracting(other)
    }
}

extension TreeSet {
    @inlinable
    public func intersection(_ other: TreeSet) -> TreeSet {
        _taking(_set.intersection(other._set))
    }

    @inlinable
    public func intersection<Value>(_ other: TreeDictionary<Element, Value>.Keys) -> TreeSet {
        filter { other.contains($0) }
    }

    @inlinable
    public func intersection(_ other: some Swift.Sequence<Element>) -> TreeSet {
        if let other = _specialize(other, for: Self.self) {
            return intersection(other)
        }

        guard let first = self.first else { return Self() }
        if other._customContainsEquatableElement(first) != nil {
            return self.filter { other.contains($0) }
        }

        var result = __SetPersistent<_Member<Element>>()
        for item in other {
            if let held = _set.trie.entry(key: _Member(item)) {
                result.insert(held.key)
            }
        }
        return TreeSet(_set: result)
    }
}

extension TreeSet {
    @inlinable
    public __consuming func subtracting(_ other: TreeSet) -> TreeSet {
        _taking(_set.subtracting(other._set))
    }

    @inlinable
    public __consuming func subtracting<V>(_ other: TreeDictionary<Element, V>.Keys) -> TreeSet {
        filter { !other.contains($0) }
    }

    @inlinable
    public __consuming func subtracting(_ other: some Swift.Sequence<Element>) -> TreeSet {
        if let other = _specialize(other, for: Self.self) {
            return subtracting(other)
        }

        guard let first = self.first else { return Self() }
        if other._customContainsEquatableElement(first) != nil {
            return self.filter { !other.contains($0) }
        }

        var result = _set
        for item in other {
            result.remove(_Member(item))
        }
        return _taking(result)
    }
}

extension TreeSet {
    @inlinable
    public func symmetricDifference(_ other: __owned TreeSet) -> TreeSet {
        if other.isEmpty { return self }
        return TreeSet(_set: _set.symmetric(difference: other._set))
    }

    @inlinable
    public func symmetricDifference<Value>(_ other: __owned TreeDictionary<Element, Value>.Keys) -> TreeSet {
        symmetricDifference(TreeSet(other))
    }

    @inlinable
    public func symmetricDifference(_ other: __owned some Swift.Sequence<Element>) -> TreeSet {
        if let other = _specialize(other, for: Self.self) {
            return symmetricDifference(other)
        }

        #if !$Embedded
            if other is any _UniqueCollection {
                var result = _set
                var changed = false
                for item in other {
                    let member = _Member(item)
                    if result.remove(member) == nil {
                        result.insert(member)
                    }
                    changed = true
                }
                return changed ? TreeSet(_set: result) : self
            }
        #endif

        return symmetricDifference(TreeSet(other))
    }
}

extension TreeSet {
    @inlinable
    public func union(_ other: __owned TreeSet) -> TreeSet {
        _taking(_set.union(other._set))
    }

    @inlinable
    public func union<Value>(_ other: __owned TreeDictionary<Element, Value>.Keys) -> TreeSet {
        union(TreeSet(other))
    }

    @inlinable
    public func union(_ other: __owned some Swift.Sequence<Element>) -> TreeSet {
        if let other = _specialize(other, for: Self.self) {
            return union(other)
        }

        var result = _set
        for item in other {
            result.insert(_Member(item))
        }
        return _taking(result)
    }
}

extension TreeSet {
    @inlinable
    public func isDisjoint(with other: TreeSet) -> Bool {
        _set.isDisjoint(with: other._set)
    }

    @inlinable
    public func isDisjoint<Value>(with other: TreeDictionary<Element, Value>.Keys) -> Bool {
        allSatisfy { !other.contains($0) }
    }

    @inlinable
    public func isDisjoint(with other: some Swift.Sequence<Element>) -> Bool {
        guard !self.isEmpty else { return true }
        if let other = _specialize(other, for: Self.self) {
            return isDisjoint(with: other)
        }
        return other.allSatisfy { !self.contains($0) }
    }
}

extension TreeSet {
    @inlinable
    public func isEqualSet(to other: TreeSet) -> Bool {
        _set == other._set
    }

    @inlinable
    public func isEqualSet<Value>(to other: TreeDictionary<Element, Value>.Keys) -> Bool {
        count == other.count && isSubset(of: other)
    }

    @inlinable
    public func isEqualSet(to other: some Swift.Sequence<Element>) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return isEqualSet(to: other)
        }

        if self.isEmpty {
            return other.allSatisfy { _ in false }
        }

        #if !$Embedded
            if other is any _UniqueCollection {
                guard other.underestimatedCount <= self.count else { return false }
                var seen = 0
                for item in other {
                    guard self.contains(item) else { return false }
                    seen &+= 1
                }
                precondition(
                    seen <= self.count,
                    "Invalid Collection '\(type(of: other))' (bad underestimatedCount)"
                )
                return seen == self.count
            }
        #endif

        var seen = TreeSet()
        var isComplete = false
        var it = other.makeIterator()
        while let item = it.next() {
            guard self.contains(item) else { return false }
            _ = seen.insert(item)
            if seen.count == self.count {
                isComplete = true
                break
            }
        }
        guard isComplete else { return false }
        while let item = it.next() {
            guard self.contains(item) else { return false }
        }
        return true
    }
}

extension TreeSet {
    @inlinable
    public func isSubset(of other: TreeSet) -> Bool {
        _set.isSubset(of: other._set)
    }

    @inlinable
    public func isSubset<Value>(of other: TreeDictionary<Element, Value>.Keys) -> Bool {
        count <= other.count && allSatisfy { other.contains($0) }
    }

    @inlinable
    public func isSubset(of other: some Swift.Sequence<Element>) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return isSubset(of: other)
        }

        var it = self.makeIterator()
        guard let first = it.next() else { return true }
        if let match = other._customContainsEquatableElement(first) {
            guard match else { return false }
            while let item = it.next() {
                guard other.contains(item) else { return false }
            }
            return true
        }

        var seen = TreeSet()
        for item in other {
            guard self.contains(item) else { continue }
            guard seen.insert(item).inserted else { continue }
            if seen.count == self.count {
                return true
            }
        }
        return false
    }
}

extension TreeSet {
    @inlinable
    public func isSuperset(of other: TreeSet) -> Bool {
        other.isSubset(of: self)
    }

    @inlinable
    public func isSuperset<Value>(of other: TreeDictionary<Element, Value>.Keys) -> Bool {
        other.allSatisfy { contains($0) }
    }

    @inlinable
    public func isSuperset(of other: some Swift.Sequence<Element>) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return isSuperset(of: other)
        }

        return other.allSatisfy { self.contains($0) }
    }
}

extension TreeSet {
    @inlinable
    public func isStrictSubset(of other: TreeSet) -> Bool {
        guard self.count < other.count else { return false }
        return isSubset(of: other)
    }

    @inlinable
    public func isStrictSubset<Value>(of other: TreeDictionary<Element, Value>.Keys) -> Bool {
        guard self.count < other.count else { return false }
        return isSubset(of: other)
    }

    @inlinable
    public func isStrictSubset(of other: some Swift.Sequence<Element>) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return isStrictSubset(of: other)
        }

        do {
            var it = self.makeIterator()
            guard let first = it.next() else {
                return other.contains(where: { _ in true })
            }
            if let match = other._customContainsEquatableElement(first) {
                guard match else { return false }
                while let item = it.next() {
                    guard other.contains(item) else { return false }
                }
                return !other.allSatisfy { self.contains($0) }
            }
        }

        var seen = TreeSet()
        var doneCollecting = false
        var isStrict = false
        var it = other.makeIterator()
        while let item = it.next() {
            if self.contains(item) {
                if !doneCollecting,
                    seen.insert(item).inserted,
                    seen.count == self.count
                {
                    if isStrict { return true }
                    seen = TreeSet()
                    doneCollecting = true
                }
            } else {
                isStrict = true
                if doneCollecting { return true }
            }
        }

        return false
    }
}

extension TreeSet {
    @inlinable
    public func isStrictSuperset(of other: TreeSet) -> Bool {
        guard self.count > other.count else { return false }
        return other.isSubset(of: self)
    }

    @inlinable
    public func isStrictSuperset<Value>(of other: TreeDictionary<Element, Value>.Keys) -> Bool {
        guard self.count > other.count else { return false }
        return isSuperset(of: other)
    }

    @inlinable
    public func isStrictSuperset(of other: some Swift.Sequence<Element>) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return isStrictSuperset(of: other)
        }

        var it = self.makeIterator()
        guard let first = it.next() else { return false }
        if let match = other._customContainsEquatableElement(first) {
            guard other.allSatisfy({ self.contains($0) }) else { return false }
            guard match else { return true }
            while let item = it.next() {
                guard other.contains(item) else { return true }
            }
            return false
        }

        var seen = TreeSet()
        for item in other {
            guard self.contains(item) else { return false }
            if seen.insert(item).inserted,
                seen.count == self.count
            {
                return false
            }
        }
        assert(seen.count < self.count)
        return true
    }
}
