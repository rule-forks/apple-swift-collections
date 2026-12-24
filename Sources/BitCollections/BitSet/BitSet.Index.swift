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

extension BitSet {
    @frozen
    public struct Index {
        @usableFromInline
        var _value: UInt

        @inlinable
        internal init(_value: UInt) {
            self._value = _value
        }
    }
}

extension BitSet.Index: Sendable {}

#if !$Embedded
    extension BitSet.Index: CustomStringConvertible {
        public var description: String {
            "\(_value)"
        }
    }

    extension BitSet.Index: CustomDebugStringConvertible {
        public var debugDescription: String {
            description
        }
    }
#endif

extension BitSet.Index: Equatable {
    @inlinable @inline(__always)
    public static func == (left: Self, right: Self) -> Bool {
        left._value == right._value
    }
}

extension BitSet.Index: Comparable {
    @inlinable @inline(__always)
    public static func < (left: Self, right: Self) -> Bool {
        left._value < right._value
    }
}

extension BitSet.Index: Hashable {
    @inlinable @inline(__always)
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_value)
    }
}
