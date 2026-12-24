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

extension UInt8 {
    @inline(__always)
    internal static var _ascii0: Self { 48 }

    @inline(__always)
    internal static var _ascii1: Self { 49 }

    @inline(__always)
    internal static var _asciiLT: Self { 60 }

    @inline(__always)
    internal static var _asciiGT: Self { 62 }
}

#if !$Embedded
    extension BitArray: CustomStringConvertible {
        public var description: String {
            _bitString
        }
    }

    extension BitArray: CustomDebugStringConvertible {
        public var debugDescription: String {
            description
        }
    }
#endif

extension BitArray {
    internal var _bitString: String {
        var result = "<"
        result.reserveCapacity(self.count + 2)
        for v in self.reversed() {
            result.append(v ? "1" : "0")
        }
        result.append(">")
        return result
    }
}
