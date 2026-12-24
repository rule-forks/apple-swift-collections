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
    package struct _Word {
        @usableFromInline
        package var value: UInt

        @inlinable
        @inline(__always)
        package init(_ value: UInt) {
            self.value = value
        }
    }
}

extension _UnsafeBitSet._Word {
    @_transparent
    @inlinable
    package static var wordShift: UInt {
        #if _pointerBitWidth(_32)
            return 5
        #elseif _pointerBitWidth(_64)
            return 6
        #else
            #error("Unsupported architecture")
        #endif
    }

    @_transparent
    @inlinable
    package static var wordMask: UInt {
        (1 &<< wordShift) &- 1
    }

    @inlinable
    @inline(__always)
    package static func wordCount(forBitCount count: UInt) -> Int {
        let width = Self._capacity
        return Int(bitPattern: (count + width - 1) / width)
    }
}

extension _UnsafeBitSet._Word {
    @inlinable
    @inline(__always)
    package static var capacity: Int {
        return UInt.bitWidth
    }

    @inlinable
    @inline(__always)
    package static var _capacity: UInt {
        UInt(bitPattern: UInt.bitWidth)
    }

    @inlinable
    @inline(__always)
    package var count: Int {
        value.nonzeroBitCount
    }

    @inlinable
    @inline(__always)
    package var isEmpty: Bool {
        value == 0
    }

    @inlinable
    @inline(__always)
    package func contains(_ bit: UInt) -> Bool {
        assert(bit >= 0 && bit < UInt.bitWidth)
        return value & (1 &<< bit) != 0
    }

    @inlinable
    @inline(__always)
    package var firstMember: UInt? {
        value._lastSetBit
    }

    @inlinable
    @inline(__always)
    @discardableResult
    package mutating func insert(_ bit: UInt) -> Bool {
        assert(bit < UInt.bitWidth)
        let mask: UInt = 1 &<< bit
        let inserted = value & mask == 0
        value |= mask
        return inserted
    }

    @inlinable
    @inline(__always)
    @discardableResult
    package mutating func remove(_ bit: UInt) -> Bool {
        assert(bit < UInt.bitWidth)
        let mask: UInt = 1 &<< bit
        let removed = (value & mask) != 0
        value &= ~mask
        return removed
    }
}

extension _UnsafeBitSet._Word {
    @inlinable
    @inline(__always)
    package mutating func insertAll(upTo bit: UInt) {
        assert(bit >= 0 && bit < Self.capacity)
        let mask: UInt = (1 as UInt &<< bit) &- 1
        value |= mask
    }

    @inlinable
    @inline(__always)
    package mutating func removeAll(upTo bit: UInt) {
        assert(bit >= 0 && bit < Self.capacity)
        let mask = UInt.max &<< bit
        value &= mask
    }

    @inlinable
    @inline(__always)
    package mutating func removeAll(from bit: UInt) {
        assert(bit >= 0 && bit < Self.capacity)
        let mask: UInt = (1 as UInt &<< bit) &- 1
        value &= mask
    }
}

extension _UnsafeBitSet._Word {
    @inlinable
    @inline(__always)
    package static var empty: Self {
        Self(0)
    }

    @inlinable
    @inline(__always)
    package static var allBits: Self {
        Self(UInt.max)
    }
}

extension _UnsafeBitSet._Word: Swift.Sequence, IteratorProtocol {
    @inlinable @inline(__always)
    package var underestimatedCount: Int {
        count
    }

    @inlinable
    package mutating func next() -> UInt? {
        guard value != 0 else { return nil }
        let bit = UInt(truncatingIfNeeded: value.trailingZeroBitCount)
        value &= value &- 1
        return bit
    }
}

extension _UnsafeBitSet._Word: Equatable {
    @inlinable
    package static func == (left: Self, right: Self) -> Bool {
        left.value == right.value
    }
}

extension _UnsafeBitSet._Word: Hashable {
    @inlinable
    package func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }
}

extension _UnsafeBitSet._Word {
    @inlinable @inline(__always)
    package mutating func formComplement() {
        self.value = ~self.value
    }
}
