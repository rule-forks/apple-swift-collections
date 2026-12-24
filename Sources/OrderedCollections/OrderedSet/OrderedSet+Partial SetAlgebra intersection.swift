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
    public __consuming func intersection(_ other: Self) -> Self {
        var result = Self()
        for item in self {
            if other.contains(item) {
                result._appendNew(item)
            }
        }
        result._checkInvariants()
        return result
    }

    @inlinable
    @inline(__always)
    public __consuming func intersection(_ other: UnorderedView) -> Self {
        intersection(other._base)
    }

    @inlinable
    public __consuming func intersection(
        _ other: some Swift.Sequence<Element>
    ) -> Self {
        unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: self.count) { bitset in
            for item in other {
                if let index = self._find(item).index {
                    unsafe bitset.insert(index)
                }
            }
            return unsafe self._extractSubset(using: bitset)
        }
    }
}
