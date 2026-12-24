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
    public func isStrictSuperset(of other: BitSet) -> Bool {
        other.isStrictSubset(of: self)
    }

    public func isStrictSuperset(of other: BitSet.Counted) -> Bool {
        other._bits.isStrictSubset(of: self)
    }

    public func isStrictSuperset(of other: Range<Int>) -> Bool {
        if other.isEmpty { return !isEmpty }
        if isEmpty { return false }
        if self[members: ..<other.lowerBound].isEmpty,
            self[members: other.upperBound...].isEmpty
        {
            return false
        }
        guard let r = other._toUInt() else { return false }
        return _count(in: r) == Int(r.upperBound - r.lowerBound)
    }

    @inlinable
    public func isStrictSuperset(of other: some Swift.Sequence<Int>) -> Bool {
        guard !isEmpty else { return false }
        if let other = _specialize(other, for: BitSet.self) {
            return isStrictSuperset(of: other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return isStrictSuperset(of: other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            return isStrictSuperset(of: other)
        }
        var seen = BitSet()
        for i in other {
            guard contains(i) else { return false }
            seen._insert(UInt(i))
        }
        return !isEqualSet(to: seen)
    }
}
