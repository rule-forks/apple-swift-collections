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

#if !$Embedded
    extension BitSet: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try _words._encodeAsUInt64(to: &container)
        }

        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            let words = try [UInt](
                _fromUInt64: &container,
                reservingCount: container.count
            )
            self.init(_words: words)
        }
    }

    extension Array where Element == UInt {
        internal func _encodeAsUInt64(
            to container: inout any UnkeyedEncodingContainer
        ) throws {
            if UInt.bitWidth == 64 {
                for word in self {
                    try container.encode(UInt64(truncatingIfNeeded: word))
                }
                return
            }
            assert(UInt.bitWidth == 32, "Unsupported platform")
            var first = true
            var w: UInt64 = 0
            for word in self {
                if first {
                    w = UInt64(truncatingIfNeeded: word)
                    first = false
                } else {
                    w |= UInt64(truncatingIfNeeded: word) &<< 32
                    try container.encode(w)
                    first = true
                }
            }
            if !first {
                try container.encode(w)
            }
        }

        internal init(
            _fromUInt64 container: inout any UnkeyedDecodingContainer,
            reservingCount count: Int? = nil
        ) throws {
            self = []
            if UInt.bitWidth == 64 {
                if let c = count {
                    self.reserveCapacity(c)
                }
                while !container.isAtEnd {
                    let v = try container.decode(UInt64.self)
                    self.append(UInt(truncatingIfNeeded: v))
                }
                return
            }
            assert(UInt.bitWidth == 32, "Unsupported platform")
            if let c = count {
                self.reserveCapacity(2 * c)
            }
            while !container.isAtEnd {
                let v = try container.decode(UInt64.self)
                self.append(UInt(truncatingIfNeeded: v))
                self.append(UInt(truncatingIfNeeded: v &>> 32))
            }
        }
    }
#endif
