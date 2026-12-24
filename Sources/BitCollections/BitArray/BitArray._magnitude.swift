// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2022 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import Bit_Vector

extension BitArray {
    @inline(__always)
    internal static func _magnitude(ofNegativeShift amount: Int) -> Int {
        assert(amount < 0)
        return Int(clamping: amount.magnitude)
    }
}

extension BitArray {
    public mutating func resizingShiftLeft(by amount: Int) {
        guard amount != 0 else { return }
        if amount > 0 {
            _resizingShiftLeft(by: amount)
        } else {
            _resizingShiftRight(by: Self._magnitude(ofNegativeShift: amount))
        }
    }

    public mutating func resizingShiftRight(by amount: Int) {
        guard amount != 0 else { return }
        if amount > 0 {
            _resizingShiftRight(by: amount)
        } else {
            _resizingShiftLeft(by: -amount)
        }
    }

    internal mutating func _resizingShiftLeft(by amount: Int) {
        assert(amount > 0)
        _extend(by: amount, with: false)
        maskingShiftLeft(by: amount)
    }

    internal mutating func _resizingShiftRight(by amount: Int) {
        assert(amount > 0)
        guard amount < count else {
            self = .init()
            return
        }
        removeSubrange(0..<amount)
    }
}

extension BitArray {
    public mutating func maskingShiftLeft(by amount: Int) {
        guard amount != 0 else { return }
        if amount > 0 {
            _base <<= Self._length(amount)
        } else {
            _base >>= Self._length(Self._magnitude(ofNegativeShift: amount))
        }
    }

    public mutating func maskingShiftRight(by amount: Int) {
        guard amount != 0 else { return }
        if amount > 0 {
            _base >>= Self._length(amount)
        } else {
            _base <<= Self._length(Self._magnitude(ofNegativeShift: amount))
        }
    }
}
