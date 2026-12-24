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

extension BitArray: Swift.Sequence {
    public typealias Element = Bool
    public typealias Iterator = IndexingIterator<BitArray>
}

extension BitArray: RandomAccessCollection, MutableCollection {
    public typealias Index = Int

    public typealias SubSequence = Slice<BitArray>

    public typealias Indices = Range<Int>

    public var count: Int {
        Int(bitPattern: _base.count)
    }

    @inlinable @inline(__always)
    public var startIndex: Int { 0 }

    @inlinable @inline(__always)
    public var endIndex: Int { count }

    @inlinable @inline(__always)
    public func index(after i: Int) -> Int { i + 1 }

    @inlinable @inline(__always)
    public func index(before i: Int) -> Int { i - 1 }

    @inlinable @inline(__always)
    public func formIndex(after i: inout Int) {
        i += 1
    }

    @inlinable @inline(__always)
    public func formIndex(before i: inout Int) {
        i -= 1
    }

    @inlinable @inline(__always)
    public func index(_ i: Int, offsetBy distance: Int) -> Int {
        i + distance
    }

    @inlinable
    public func index(
        _ i: Index,
        offsetBy distance: Int,
        limitedBy limit: Index
    ) -> Index? {
        let l = self.distance(from: i, to: limit)
        if distance > 0 ? l >= 0 && l < distance : l <= 0 && distance < l {
            return nil
        }
        return index(i, offsetBy: distance)
    }

    @inlinable @inline(__always)
    public func distance(from start: Int, to end: Int) -> Int {
        end - start
    }

    public subscript(position: Int) -> Bool {
        get {
            precondition(position >= 0 && position < count, "Index out of bounds")
            return _base[Self._position(position)]
        }
        set {
            precondition(position >= 0 && position < count, "Index out of bounds")
            _base[Self._position(position)] = newValue
        }
    }
}
