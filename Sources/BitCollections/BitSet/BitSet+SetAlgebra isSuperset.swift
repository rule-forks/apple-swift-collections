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
    public func isSuperset(of other: BitSet) -> Bool {
        other.isSubset(of: self)
    }

    public func isSuperset(of other: BitSet.Counted) -> Bool {
        isSuperset(of: other._bits)
    }

    public func isSuperset(of other: Range<Int>) -> Bool {
        if other.isEmpty { return true }
        guard let r = other._toUInt() else { return false }
        return _count(in: r) == Int(r.upperBound - r.lowerBound)
    }

    @inlinable
    public func isSuperset(of other: some Swift.Sequence<Int>) -> Bool {
        if let other = _specialize(other, for: BitSet.self) {
            return self.isSuperset(of: other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return self.isSuperset(of: other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            return self.isSuperset(of: other)
        }
        for i in other {
            guard let i = UInt(exactly: i) else { return false }
            if !_contains(i) { return false }
        }
        return true
    }
}
