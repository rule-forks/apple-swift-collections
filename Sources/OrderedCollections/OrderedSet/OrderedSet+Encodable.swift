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
    extension OrderedSet: Encodable where Element: Encodable {
        @inlinable
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(ContiguousArray(_elements))
        }
    }

    extension OrderedSet: Decodable where Element: Decodable {
        @inlinable
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let elements = try container.decode(ContiguousArray<Element>.self)

            let (members, end) = _Members._building(untilFirstDuplicateIn: elements)
            guard end == elements.endIndex else {
                let context = DecodingError.Context(
                    codingPath: container.codingPath,
                    debugDescription: "Decoded elements aren't unique (first duplicate at offset \(end))"
                )
                throw DecodingError.dataCorrupted(context)
            }
            self.init(_uniqueElements: members)
        }
    }
#endif
