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

import Bitset

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension BitSet {
    public func isSubset(of other: BitSet) -> Bool {
        _base.relation.isSubset(of: other._base)
    }

    public func isSubset(of other: BitSet.Counted) -> Bool {
        self.isSubset(of: other._bits)
    }

    public func isSubset(of other: Range<Int>) -> Bool {
        _count(in: other._clampedToUInt()) == count
    }

    @inlinable
    public func isSubset(of other: some Swift.Sequence<Int>) -> Bool {
        if let other = _specialize(other, for: BitSet.self) {
            return self.isSubset(of: other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return self.isSubset(of: other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            return self.isSubset(of: other)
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

        var t = self
        for i in other {
            guard let i = UInt(exactly: i) else { continue }
            if t._remove(i), t.isEmpty { return true }
        }
        assert(!t.isEmpty)
        return false
    }
}
