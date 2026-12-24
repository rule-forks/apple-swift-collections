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

#if !$Embedded
    extension Deque: Encodable where Element: Encodable {
        @inlinable
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            for element in self {
                try container.encode(element)
            }
        }
    }

    extension Deque: Decodable where Element: Decodable {
        @inlinable
        public init(from decoder: any Decoder) throws {
            self.init()

            var container = try decoder.unkeyedContainer()
            if let count = container.count {
                self.reserveCapacity(count)
            }
            while !container.isAtEnd {
                let element = try container.decode(Element.self)
                self.append(element)
            }
        }
    }
#endif
