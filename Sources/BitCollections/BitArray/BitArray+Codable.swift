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

#if !$Embedded
    extension BitArray: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(UInt64(truncatingIfNeeded: count))
            try Array(_base.words)._encodeAsUInt64(to: &container)
        }

        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            func corrupted(_ description: String) -> DecodingError {
                DecodingError.dataCorrupted(
                    DecodingError.Context(
                        codingPath: container.codingPath,
                        debugDescription: description
                    )
                )
            }
            guard let count = Int(exactly: try container.decode(UInt64.self)) else {
                throw corrupted("Bit Array too long")
            }
            var words = try [UInt](
                _fromUInt64: &container,
                reservingCount: container.count.map { Swift.max(1, $0) - 1 }
            )
            #if _pointerBitWidth(_32)
                if count <= (words.count - 1) * UInt.bitWidth {
                    guard words.removeLast() == 0 else {
                        throw corrupted("Unexpected bits after end")
                    }
                }
            #endif
            guard
                count <= words.count * UInt.bitWidth,
                count > (words.count - 1) * UInt.bitWidth
            else {
                throw corrupted("Decoded words don't match expected count")
            }
            let bit = count % UInt.bitWidth
            if bit > 0, let last = words.last, last >> bit != 0 {
                throw corrupted("Unexpected bits after end")
            }
            self.init(
                _base: Bit.Vector.Dynamic(words: words, count: Self._length(count))
            )
        }
    }
#endif
