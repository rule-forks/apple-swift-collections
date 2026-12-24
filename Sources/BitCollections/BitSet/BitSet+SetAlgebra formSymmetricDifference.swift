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
    public mutating func formSymmetricDifference(_ other: BitSet) {
        _base.formSymmetricDifference(other._base)
        _base.compact()
    }

    public mutating func formSymmetricDifference(_ other: BitSet.Counted) {
        formSymmetricDifference(other._bits)
    }

    public mutating func formSymmetricDifference(_ other: Range<Int>) {
        guard let other = other._toUInt() else {
            preconditionFailure("Invalid range")
        }
        _base.formSymmetricDifference(Self._ordinals(other))
        _base.compact()
    }

    @inlinable
    public mutating func formSymmetricDifference(
        _ other: __owned some Swift.Sequence<Int>
    ) {
        if let other = _specialize(other, for: Range<Int>.self) {
            formSymmetricDifference(other)
            return
        }
        formSymmetricDifference(BitSet(other))
    }
}
