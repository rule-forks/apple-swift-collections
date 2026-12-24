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
    public __consuming func symmetricDifference(_ other: __owned Self) -> Self {
        unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: self.count) { bitset1 in
            unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: other.count) { bitset2 in
                unsafe bitset1.insertAll(upTo: self.count)
                for item in other {
                    if let index = self._find(item).index {
                        unsafe bitset1.remove(index)
                    }
                }
                unsafe bitset2.insertAll(upTo: other.count)
                for item in self {
                    if let index = other._find(item).index {
                        unsafe bitset2.remove(index)
                    }
                }
                var result = unsafe self._extractSubset(
                    using: bitset1,
                    extraCapacity: bitset2.count
                )
                for unsafe offset in unsafe bitset2 {
                    result._appendNew(other._elements[Int(bitPattern: offset)])
                }
                result._checkInvariants()
                return result
            }
        }
    }

    @inlinable
    @inline(__always)
    public __consuming func symmetricDifference(
        _ other: __owned UnorderedView
    ) -> Self {
        symmetricDifference(other._base)
    }

    @inlinable
    public __consuming func symmetricDifference(
        _ other: __owned some Swift.Sequence<Element>
    ) -> Self {
        unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: self.count) { bitset in
            var new = Self()
            unsafe bitset.insertAll(upTo: self.count)
            for item in other {
                if let index = self._find(item).index {
                    unsafe bitset.remove(index)
                } else {
                    new.append(item)
                }
            }
            var result = unsafe _extractSubset(using: bitset, extraCapacity: new.count)
            for item in new._elements {
                result._appendNew(item)
            }
            result._checkInvariants()
            return result
        }
    }
}
