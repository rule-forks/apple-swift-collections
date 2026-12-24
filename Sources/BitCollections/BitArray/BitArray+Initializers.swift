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
    public init(_ set: BitSet) {
        guard let l = set.last else {
            self.init()
            return
        }
        self.init(
            _base: Bit.Vector.Dynamic(words: set._words, count: Self._length(l + 1))
        )
    }

    public init(bitPattern value: some BinaryInteger) {
        let words = value.words
        let count = value.bitWidth
        precondition(
            words.count == (count + UInt.bitWidth - 1) / UInt.bitWidth,
            "Inconsistent bitWidth"
        )
        self.init(
            _base: Bit.Vector.Dynamic(words: words, count: Self._length(count))
        )
    }

    public init(minimumCapacity: Int) {
        self.init()
        reserveCapacity(minimumCapacity)
    }
}

extension BitArray {
    @usableFromInline
    internal func _foreachTwosComplementWordDownward(
        isSigned: Bool,
        body: (Int, UInt) -> Bool
    ) -> Bool {
        let words = _base.words
        guard let last = words.last else { return false }

        var isNegative = false
        let top = words.count - 1
        if isSigned, self[count - 1] {
            isNegative = true
            let used = count - top * UInt.bitWidth
            let extended = used < UInt.bitWidth ? last | (UInt.max << used) : last
            if !body(top, extended) { return isNegative }
        } else if !body(top, last) {
            return isNegative
        }
        for i in stride(from: top - 1, through: 0, by: -1) {
            if !body(i, words[i]) { return isNegative }
        }
        return isNegative
    }
}
