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

internal typealias _BitIndex = Index<Bit>
internal typealias _BitCount = Index<Bit>.Count

public struct BitArray {
    internal var _base: Bit.Vector.Dynamic
}

extension BitArray: Sendable {}

extension BitArray {
    internal static func _length(_ n: Int) -> _BitCount {
        _BitCount(Cardinal(UInt(n)))
    }

    internal static func _position(_ i: Int) -> _BitIndex {
        _length(i).map(Ordinal.init)
    }

    internal static func _positions(_ range: Range<Int>) -> Range<_BitIndex> {
        _position(range.lowerBound)..<_position(range.upperBound)
    }

    internal static func _checked<R>(
        _ body: () throws(Bit.Vector.Dynamic.Error) -> R
    ) -> R {
        do {
            return try body()
        } catch {
            preconditionFailure("Index out of bounds")
        }
    }

    internal static func _vector(
        _ base: Bit.Vector.Dynamic,
        _ range: Range<Int>
    ) -> Bit.Vector.Dynamic {
        var result = base
        let count = Int(bitPattern: result.count)
        _checked { () throws(Bit.Vector.Dynamic.Error) in
            try result.remove(_positions(range.upperBound..<count))
            try result.remove(_positions(0..<range.lowerBound))
        }
        return result
    }

    internal mutating func _removeLast(_ n: Int) {
        precondition(n >= 0 && n <= count)
        let range = Self._positions(count - n..<count)
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.remove(range)
        }
    }

    internal mutating func _extend(by n: Int, with paddingBit: Bool = false) {
        precondition(n >= 0)
        let end = Self._position(count)
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.insert(repeating: Bit(paddingBit), count: Self._length(n), at: end)
        }
    }

    internal mutating func _insert(_ other: Bit.Vector.Dynamic, at i: Int) {
        precondition(i >= 0 && i <= count, "Index out of bounds")
        Self._checked { () throws(Bit.Vector.Dynamic.Error) in
            try _base.insert(contentsOf: other, at: Self._position(i))
        }
    }
}
