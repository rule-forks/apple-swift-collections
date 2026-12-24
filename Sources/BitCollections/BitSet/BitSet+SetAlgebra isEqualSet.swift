// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2022 - 2026 Apple Inc. and the Swift project authors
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
    public func isEqualSet(to other: BitSet) -> Bool {
        self._base == other._base
    }

    public func isEqualSet(to other: BitSet.Counted) -> Bool {
        self.isEqualSet(to: other._bits)
    }

    public func isEqualSet(to other: Range<Int>) -> Bool {
        if other.isEmpty { return isEmpty }
        guard let other = other._toUInt() else { return false }
        let count = self.count
        return count == Int(other.upperBound - other.lowerBound)
            && _count(in: other) == count
    }

    public func isEqualSet(to other: some Swift.Sequence<Int>) -> Bool {
        if let other = _specialize(other, for: BitSet.self) {
            return isEqualSet(to: other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return isEqualSet(to: other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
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
                    guard let item = UInt(exactly: item) else { return false }
                    guard self._contains(item) else { return false }
                    seen &+= 1
                }
                precondition(
                    seen <= self.count,
                    "Invalid Collection '\(type(of: other))' (bad underestimatedCount)"
                )
                return seen == self.count
            }
        #endif

        var seen = BitSet()
        var missing = self.count
        var it = other.makeIterator()
        while let item = it.next() {
            guard let item = UInt(exactly: item), self._contains(item) else { return false }
            if missing > 0, seen._insert(item) {
                missing &-= 1
            }
        }
        return missing == 0
    }
}
