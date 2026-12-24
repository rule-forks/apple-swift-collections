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
    @inline(__always)
    public __consuming func subtracting(_ other: Self) -> Self {
        _subtracting(other)
    }

    @inlinable
    @inline(__always)
    public __consuming func subtracting(_ other: UnorderedView) -> Self {
        subtracting(other._base)
    }

    @inlinable
    @inline(__always)
    public __consuming func subtracting(_ other: some Swift.Sequence<Element>) -> Self {
        _subtracting(other)
    }

    @inlinable
    __consuming func _subtracting(_ other: some Swift.Sequence<Element>) -> Self {
        guard count > 0 else { return Self() }
        return unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: count) { difference in
            unsafe difference.insertAll(upTo: count)
            var c = count
            for item in other {
                if let index = self._find(item).index {
                    if unsafe difference.remove(index) {
                        c &-= 1
                        if c == 0 {
                            return Self()
                        }
                    }
                }
            }
            assert(c > 0)
            return unsafe _extractSubset(using: difference, count: c)
        }
    }
}
