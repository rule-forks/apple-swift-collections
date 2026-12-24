// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2023 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if !$Embedded
    extension BitArray: LosslessStringConvertible {
        public init?(_ description: String) {
            var digits = description[...]
            if digits.utf8.first == ._asciiLT, digits.utf8.last == ._asciiGT {
                digits = digits.dropFirst().dropLast()
            }
            guard let bits = Self(_utf8Digits: digits.utf8) else {
                return nil
            }
            self = bits
        }

        internal init?(_utf8Digits utf8: some Swift.Collection<UInt8>) {
            let c = utf8.count
            self.init(repeating: false, count: c)
            var i = c &- 1
            for byte in utf8 {
                if byte == ._ascii1 {
                    self[i] = true
                } else {
                    guard byte == ._ascii0 else { return nil }
                }
                i &-= 1
            }
        }
    }
#endif
