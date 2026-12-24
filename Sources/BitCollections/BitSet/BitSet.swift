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

public struct BitSet {
    internal var _base: Bitset

    internal init(_base: Bitset) {
        self._base = _base
        self._base.compact()
        _checkInvariants()
    }
}

extension BitSet: Sendable {}

extension BitSet {
    internal static func _ordinal(_ value: UInt) -> Ordinal {
        Ordinal(value)
    }

    internal static func _ordinals(_ range: Range<UInt>) -> Range<Ordinal> {
        _ordinal(range.lowerBound)..<_ordinal(range.upperBound)
    }

    internal var _endValue: UInt {
        UInt(bitPattern: _base.wordCount) &* UInt(UInt.bitWidth)
    }

    internal var _words: [UInt] {
        (0..<_base.wordCount).map { _base.word(at: $0) }
    }

    internal func _member(atOrAfter value: UInt) -> UInt? {
        guard value < _endValue else { return nil }
        return _base.first(from: Self._ordinal(value)).map {
            UInt(bitPattern: Int(bitPattern: $0))
        }
    }

    internal func _count(in range: Range<UInt>) -> Int {
        _base.count(in: Self._ordinals(range))
    }
}
