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

import Bit_Vector

extension BitArray {
    public mutating func fill(with value: Bool = true) {
        fill(in: 0..<count, with: value)
    }

    public mutating func fill(in range: Range<Int>, with value: Bool = true) {
        precondition(
            range.lowerBound >= 0 && range.upperBound <= count,
            "Range out of bounds"
        )
        let positions = Self._positions(range)
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.fill(positions, with: Bit(value))
        }
    }

    public mutating func fill(
        in range: some RangeExpression<Int>,
        with value: Bool = true
    ) {
        fill(in: range.relative(to: self), with: value)
    }
}
