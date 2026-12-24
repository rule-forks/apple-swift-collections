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

import Bitset

extension BitSet {
    public static func random(upTo limit: Int) -> BitSet {
        var rng = SystemRandomNumberGenerator()
        return random(upTo: limit, using: &rng)
    }

    public static func random(
        upTo limit: Int,
        using rng: inout some RandomNumberGenerator
    ) -> BitSet {
        precondition(limit >= 0, "Invalid limit value")
        guard limit > 0 else { return BitSet() }
        var base = Bitset(
            words: (0...(limit - 1) / UInt.bitWidth).map { _ in
                rng.next() as UInt
            }
        )
        base.formIntersection(_ordinals(0..<UInt(limit)))
        return BitSet(_base: base)
    }
}
