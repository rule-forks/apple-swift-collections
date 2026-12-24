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
    public mutating func subtract(_ other: BitSet) {
        _base.subtract(other._base)
        _base.compact()
    }

    public mutating func subtract(_ other: BitSet.Counted) {
        subtract(other._bits)
    }

    public mutating func subtract(_ other: Range<Int>) {
        _subtract(other._clampedToUInt())
    }

    @usableFromInline
    internal mutating func _subtract(_ other: Range<UInt>) {
        _base.subtract(Self._ordinals(other))
        _base.compact()
    }

    @inlinable
    public mutating func subtract(_ other: some Swift.Sequence<Int>) {
        if let other = _specialize(other, for: BitSet.self) {
            self.subtract(other)
            return
        }
        if let other = _specialize(other, for: BitSet.Counted.self) {
            self.subtract(other)
            return
        }
        if let other = _specialize(other, for: Range<Int>.self) {
            self.subtract(other)
            return
        }
        var it = other.makeIterator()
        _subtract {
            while let value = it.next() {
                if let value = UInt(exactly: value) {
                    return value
                }
            }
            return nil
        }
    }

    @usableFromInline
    internal mutating func _subtract(_ next: () -> UInt?) {
        while let value = next() {
            _remove(value)
        }
    }
}
