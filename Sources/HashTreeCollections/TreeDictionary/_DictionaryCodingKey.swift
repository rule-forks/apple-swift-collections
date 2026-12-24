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

#if !$Embedded

    internal struct _DictionaryCodingKey: CodingKey {
        internal let stringValue: String
        internal let intValue: Int?

        internal init(stringValue: String) {
            self.stringValue = stringValue
            self.intValue = Int(stringValue)
        }

        internal init(intValue: Int) {
            self.stringValue = "\(intValue)"
            self.intValue = intValue
        }

        fileprivate init(codingKey: any CodingKey) {
            self.stringValue = codingKey.stringValue
            self.intValue = codingKey.intValue
        }
    }

    extension TreeDictionary: Encodable
    where Key: Encodable, Value: Encodable {
        public func encode(to encoder: any Encoder) throws {
            if Key.self == String.self {
                var container = encoder.container(keyedBy: _DictionaryCodingKey.self)
                for (key, value) in self {
                    guard let name = key as? String else { preconditionFailure("The key is a String") }
                    let codingKey = _DictionaryCodingKey(stringValue: name)
                    try container.encode(value, forKey: codingKey)
                }
                return
            }
            if Key.self == Int.self {
                var container = encoder.container(keyedBy: _DictionaryCodingKey.self)
                for (key, value) in self {
                    guard let number = key as? Int else { preconditionFailure("The key is an Int") }
                    let codingKey = _DictionaryCodingKey(intValue: number)
                    try container.encode(value, forKey: codingKey)
                }
                return
            }
            if #available(macOS 12.3, iOS 15.4, watchOS 8.5, tvOS 15.4, *),
                Key.self is any CodingKeyRepresentable.Type
            {
                var container = encoder.container(keyedBy: _DictionaryCodingKey.self)
                for (key, value) in self {
                    guard let representable = key as? any CodingKeyRepresentable else {
                        preconditionFailure("The key is CodingKeyRepresentable")
                    }
                    let codingKey = representable.codingKey
                    let dictionaryCodingKey = _DictionaryCodingKey(codingKey: codingKey)
                    try container.encode(value, forKey: dictionaryCodingKey)
                }
                return
            }
            var container = encoder.unkeyedContainer()
            for (key, value) in self {
                try container.encode(key)
                try container.encode(value)
            }
        }
    }

    extension TreeDictionary: Decodable
    where Key: Decodable, Value: Decodable {
        public init(from decoder: any Decoder) throws {
            self.init()

            if Key.self == String.self {
                let container = try decoder.container(keyedBy: _DictionaryCodingKey.self)
                for key in container.allKeys {
                    let value = try container.decode(Value.self, forKey: key)
                    guard let name = key.stringValue as? Key else { preconditionFailure("The key is a String") }
                    self[name] = value
                }
                return
            }
            if Key.self == Int.self {
                let container = try decoder.container(keyedBy: _DictionaryCodingKey.self)
                for key in container.allKeys {
                    guard key.intValue != nil else {
                        var codingPath = decoder.codingPath
                        codingPath.append(key)
                        throw DecodingError.typeMismatch(
                            Int.self,
                            DecodingError.Context(
                                codingPath: codingPath,
                                debugDescription: "Expected Int key but found String key instead."
                            )
                        )
                    }

                    let value = try container.decode(Value.self, forKey: key)
                    guard let number = key.intValue as? Key else { preconditionFailure("The key is an Int") }
                    self[number] = value
                }
                return
            }

            if #available(macOS 12.3, iOS 15.4, watchOS 8.5, tvOS 15.4, *),
                let keyType = Key.self as? any CodingKeyRepresentable.Type
            {
                let container = try decoder.container(keyedBy: _DictionaryCodingKey.self)
                for codingKey in container.allKeys {
                    guard let key: Key = keyType.init(codingKey: codingKey) as? Key else {
                        throw DecodingError.dataCorruptedError(
                            forKey: codingKey,
                            in: container,
                            debugDescription: "Could not convert key to type \(Key.self)"
                        )
                    }
                    let value: Value = try container.decode(Value.self, forKey: codingKey)
                    self[key] = value
                }
                return
            }

            var container = try decoder.unkeyedContainer()

            if let count = container.count {
                guard count % 2 == 0 else {
                    throw DecodingError.dataCorrupted(
                        DecodingError.Context(
                            codingPath: decoder.codingPath,
                            debugDescription: "Expected collection of key-value pairs; encountered odd-length array instead."
                        )
                    )
                }
            }

            while !container.isAtEnd {
                let key = try container.decode(Key.self)

                guard !container.isAtEnd else {
                    throw DecodingError.dataCorrupted(
                        DecodingError.Context(
                            codingPath: decoder.codingPath,
                            debugDescription: "Unkeyed container reached end before value in key-value pair."
                        )
                    )
                }

                let value = try container.decode(Value.self)
                self[key] = value
            }
        }
    }

#endif
