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
    public func isStrictSubset(of other: Self) -> Bool {
        self.count < other.count && self.isSubset(of: other)
    }

    @inlinable
    @inline(__always)
    public func isStrictSubset(of other: UnorderedView) -> Bool {
        isStrictSubset(of: other._base)
    }

    @inlinable
    public func isStrictSubset(of other: Set<Element>) -> Bool {
        self.count < other.count && self.isSubset(of: other)
    }

    @inlinable
    public func isStrictSubset(
        of other: some Swift.Sequence<Element>
    ) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return self.isStrictSubset(of: other)
        }
        if let other = _specialize(other, for: Set<Element>.self) {
            return self.isStrictSubset(of: other)
        }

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

        return unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: count) { seen in
            var isKnownStrict = false
            var c = 0
            for item in other {
                if let index = _find(item).index {
                    if unsafe seen.insert(index) {
                        c &+= 1
                        if c == self.count, isKnownStrict {
                            return true
                        }
                    }
                } else {
                    if !isKnownStrict, c == self.count { return true }
                    isKnownStrict = true
                }
            }
            return false
        }
    }
}
