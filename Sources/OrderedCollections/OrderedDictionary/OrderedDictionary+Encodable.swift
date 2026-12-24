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
    extension OrderedDictionary: Encodable where Key: Encodable, Value: Encodable {
        @inlinable
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            for (key, value) in self {
                try container.encode(key)
                try container.encode(value)
            }
        }
    }

    extension OrderedDictionary: Decodable where Key: Decodable, Value: Decodable {
        @inlinable
        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()

            self.init()
            while !container.isAtEnd {
                let key = try container.decode(Key.self)
                let (index, bucket) = self._keys._find(key)
                guard index == nil else {
                    let context = DecodingError.Context(
                        codingPath: container.codingPath,
                        debugDescription: "Duplicate key at offset \(container.currentIndex - 1)"
                    )
                    throw DecodingError.dataCorrupted(context)
                }

                guard !container.isAtEnd else {
                    throw DecodingError.dataCorrupted(
                        DecodingError.Context(
                            codingPath: container.codingPath,
                            debugDescription: "Unkeyed container reached end before value in key-value pair"
                        )
                    )
                }
                let value = try container.decode(Value.self)
                _keys._appendNew(key, in: bucket)
                _values.append(value)
            }
            _checkInvariants()
        }
    }
#endif
