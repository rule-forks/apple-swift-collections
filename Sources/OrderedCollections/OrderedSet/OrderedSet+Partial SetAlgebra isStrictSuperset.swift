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
    public import InternalCollectionsUtilities
#endif

extension OrderedSet {
    @inlinable
    public func isStrictSuperset(of other: Self) -> Bool {
        self.count > other.count && other.isSubset(of: self)
    }

    @inlinable
    @inline(__always)
    public func isStrictSuperset(of other: UnorderedView) -> Bool {
        isStrictSuperset(of: other._base)
    }

    @inlinable
    public func isStrictSuperset(of other: Set<Element>) -> Bool {
        self.count > other.count && other.isSubset(of: self)
    }

    @inlinable
    public func isStrictSuperset(
        of other: some Swift.Sequence<Element>
    ) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return self.isStrictSuperset(of: other)
        }
        if let other = _specialize(other, for: Set<Element>.self) {
            return self.isStrictSuperset(of: other)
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

        return unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: count) { seen in
            var c = 0
            for item in other {
                guard let index = _find(item).index else {
                    return false
                }
                if unsafe seen.insert(index) {
                    c &+= 1
                    if c == self.count {
                        return false
                    }
                }
            }
            return c < self.count
        }
    }
}
