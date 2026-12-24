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
    public func union(_ other: BitSet) -> BitSet {
        var result = self
        result.formUnion(other)
        return result
    }

    public func union(_ other: BitSet.Counted) -> BitSet {
        union(other._bits)
    }

    public func union(_ other: Range<Int>) -> BitSet {
        var result = self
        result.formUnion(other)
        return result
    }

    @inlinable
    public func union(_ other: __owned some Swift.Sequence<Int>) -> BitSet {
        if let other = _specialize(other, for: BitSet.self) {
            return union(other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return union(other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            return union(other)
        }
        var result = self
        result.formUnion(other)
        return result
    }
}
