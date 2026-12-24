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
    public static func randomBits(count: Int) -> BitArray {
        var rng = SystemRandomNumberGenerator()
        return randomBits(count: count, using: &rng)
    }

    public static func randomBits(
        count: Int,
        using rng: inout some RandomNumberGenerator
    ) -> BitArray {
        precondition(count >= 0, "Invalid count")
        guard count > 0 else { return BitArray() }
        let words = (0..<(count - 1) / UInt.bitWidth + 1).map { _ in
            rng.next() as UInt
        }
        return BitArray(
            _base: Bit.Vector.Dynamic(words: words, count: _length(count))
        )
    }
}
