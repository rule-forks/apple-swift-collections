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

// Changed by rule-forks from the original. The changes are in the history of this repository.

extension OrderedSet {
    @inlinable
    package static var _minimumScale: Int { 5 }

    @inlinable
    package static var _maximumScale: Int {
        let logarithm = Int.bitWidth - 1 - (Int.bitWidth - 1).leadingZeroBitCount
        return Swift.min(Int.bitWidth - 2 - logarithm, 56)
    }

    @inlinable
    package static var _maximumUnhashedCount: Int {
        (1 &<< (_minimumScale - 1)) - 1
    }

    @inlinable
    package static func _minimumCapacity(forScale scale: Int) -> Int {
        guard scale >= _minimumScale else { return 0 }
        return (1 &<< scale) / 4
    }

    @inlinable
    package static func _maximumCapacity(forScale scale: Int) -> Int {
        guard scale >= _minimumScale else { return _maximumUnhashedCount }
        return ((1 &<< scale) * 3) / 4
    }

    @inlinable
    package static func _scale(forCapacity capacity: Int) -> Int {
        guard capacity > _maximumUnhashedCount else { return 0 }
        precondition(
            capacity <= _maximumCapacity(forScale: _maximumScale),
            "Hash table capacity overflow"
        )
        let minimumEntries = Swift.max((capacity * 4 + 2) / 3, capacity + 1)
        return Int.bitWidth - (Swift.max(minimumEntries, 2) - 1).leadingZeroBitCount
    }

    @inlinable
    package static func _biasRange(scale: Int) -> Range<Int> {
        guard scale != 0 else { return 0..<1 }
        return 0..<(1 &<< scale) - 1
    }
}
