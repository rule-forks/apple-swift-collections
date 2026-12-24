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
// Changed by rule.codes: what no module uses any more is taken out.

extension _UnsafeBitSet {
    @frozen
    @usableFromInline
    @safe
    package struct Index: Comparable, Hashable {

        @usableFromInline
        package var value: UInt

        @inlinable
        package init(_ value: UInt) {
            self.value = value
        }

        @inlinable
        package init(_ value: Int) {
            self.value = UInt(value)
        }

        @inlinable
        package init(word: Int, bit: UInt) {
            assert(word >= 0 && word <= Int.max / _Word.capacity)
            assert(bit < _Word.capacity)
            self.value = UInt(word &* _Word.capacity) &+ bit
        }
    }
}

extension _UnsafeBitSet.Index {
    @inlinable
    package var word: Int {
        Int(truncatingIfNeeded: value / _Word._capacity)
    }

    @inlinable
    package var bit: UInt {
        value % _Word._capacity
    }

    @inlinable
    package var split: (word: Int, bit: UInt) {
        (word, bit)
    }

    @inlinable
    package static func == (left: Self, right: Self) -> Bool {
        left.value == right.value
    }

    @inlinable
    package static func < (left: Self, right: Self) -> Bool {
        left.value < right.value
    }

    @inlinable
    package func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }
}

extension _UnsafeBitSet.Index {
    @usableFromInline
    internal typealias _Word = _UnsafeBitSet._Word
}
