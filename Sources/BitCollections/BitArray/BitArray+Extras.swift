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
    public mutating func insert(
        repeating value: Bool,
        count: Int,
        at index: Int
    ) {
        precondition(count >= 0, "Cannot add a negative number of items")
        precondition(index >= 0 && index <= self.count, "Index out of bounds")
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.insert(
                repeating: Bit(value),
                count: Self._length(count),
                at: Self._position(index)
            )
        }
    }

    public mutating func append(repeating value: Bool, count: Int) {
        precondition(count >= 0, "Cannot add a negative number of items")
        _extend(by: count, with: value)
    }
}

extension BitArray {
    public mutating func truncateOrExtend(
        toCount count: Int,
        with padding: Bool = false
    ) {
        precondition(count >= 0, "Cannot set a negative count")
        if count < self.count {
            _removeLast(self.count - count)
        } else if count > self.count {
            _extend(by: count - self.count, with: padding)
        }
    }
}
