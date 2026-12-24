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
    public func isDisjoint(with other: BitSet) -> Bool {
        _base.relation.isDisjoint(with: other._base)
    }

    public func isDisjoint(with other: BitSet.Counted) -> Bool {
        self.isDisjoint(with: other._bits)
    }

    public func isDisjoint(with other: Range<Int>) -> Bool {
        _count(in: other._clampedToUInt()) == 0
    }

    @inlinable
    public func isDisjoint(with other: some Swift.Sequence<Int>) -> Bool {
        if let other = _specialize(other, for: BitSet.self) {
            return self.isDisjoint(with: other)
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            return self.isDisjoint(with: other)
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            return self.isDisjoint(with: other)
        }
        for value in other {
            guard !contains(value) else { return false }
        }
        return true
    }
}
