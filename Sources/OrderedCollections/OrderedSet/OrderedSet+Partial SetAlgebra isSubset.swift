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
    public func isSubset(of other: Self) -> Bool {
        guard other.count >= self.count else { return false }
        for item in self {
            guard other.contains(item) else { return false }
        }
        return true
    }

    @inlinable
    @inline(__always)
    public func isSubset(of other: UnorderedView) -> Bool {
        isSubset(of: other._base)
    }

    @inlinable
    public func isSubset(of other: Set<Element>) -> Bool {
        guard other.count >= self.count else { return false }
        for item in self {
            guard other.contains(item) else { return false }
        }
        return true
    }

    @inlinable
    public func isSubset(
        of other: some Swift.Sequence<Element>
    ) -> Bool {
        guard !isEmpty else { return true }

        if let other = _specialize(other, for: Self.self) {
            return isSubset(of: other)
        }

        var it = self.makeIterator()
        let first = it.next()!
        if let match = other._customContainsEquatableElement(first) {
            guard match else { return false }
            while let item = it.next() {
                guard other.contains(item) else { return false }
            }
            return true
        }

        return unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: count) { seen in
            var c = 0
            for item in other {
                if let index = _find(item).index {
                    if unsafe seen.insert(index) {
                        c &+= 1
                        if c == self.count {
                            return true
                        }
                    }
                }
            }
            return false
        }
    }
}
