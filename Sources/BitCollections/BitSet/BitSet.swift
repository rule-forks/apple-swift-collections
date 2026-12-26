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

public import Bitset

public struct BitSet {
    @usableFromInline
    internal var _base: Bitset

    internal init(_base: Bitset) {
        self._base = _base
        self._base.compact()
        _checkInvariants()
    }
}

extension BitSet: Sendable {}

extension BitSet {
    @inlinable
    internal static func _ordinal(_ value: UInt) -> Ordinal {
        Ordinal(value)
    }

    internal static func _ordinals(_ range: Range<UInt>) -> Range<Ordinal> {
        _ordinal(range.lowerBound)..<_ordinal(range.upperBound)
    }

    @inlinable
    internal var _endValue: UInt {
        UInt(bitPattern: _base.occupiedWordCount) &* UInt(UInt.bitWidth)
    }

    internal var _words: [UInt] {
        Array(_base.words)
    }

    @inlinable
    internal func _member(atOrAfter value: UInt) -> UInt? {
        return _base.first(from: Self._ordinal(value)).map {
            UInt(bitPattern: Int(bitPattern: $0))
        }
    }

    internal func _count(in range: Range<UInt>) -> Int {
        Int(bitPattern: _base.count(in: Self._ordinals(range)))
    }
}
