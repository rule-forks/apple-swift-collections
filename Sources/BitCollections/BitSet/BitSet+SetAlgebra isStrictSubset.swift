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
    public func isStrictSubset(of other: BitSet) -> Bool {
        isSubset(of: other) && _base != other._base
    }

    public func isStrictSubset(of other: BitSet.Counted) -> Bool {
        isStrictSubset(of: other._bits)
    }

    public func isStrictSubset(of other: Range<Int>) -> Bool {
        isSubset(of: other) && !isSuperset(of: other)
    }

    @inlinable
    public func isStrictSubset(of other: some Swift.Sequence<Int>) -> Bool {
        if let other = _specialize(other, for: BitSet.self) {
            return isStrictSubset(of: other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return isStrictSubset(of: other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            return isStrictSubset(of: other)
        }

        if isEmpty {
            var it = other.makeIterator()
            return it.next() != nil
        }

        let selfCount = self.count
        var seen = BitSet()
        var strict = false
        var it = other.makeIterator()
        var c = 0
        while let i = it.next() {
            guard self.contains(i) else {
                strict = true
                continue
            }
            if seen._insert(UInt(i)) {
                c &+= 1
                if c == selfCount {
                    while !strict, let i = it.next() {
                        strict = !self.contains(i)
                    }
                    return strict
                }
            }
        }
        assert(c < selfCount)
        return false
    }
}
