// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2019 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

extension TreeDictionary {
    @frozen
    public struct Index {
        @usableFromInline
        internal let _stamp: UInt

        @usableFromInline
        internal var _rank: Int

        @usableFromInline
        internal var _location: _Location

        @inlinable
        internal init(_stamp: UInt, rank: Int, location: _Location) {
            self._stamp = _stamp
            self._rank = rank
            self._location = location
        }
    }
}

extension TreeDictionary.Index: Sendable where Key: Sendable, Value: Sendable {}

extension TreeDictionary.Index: Equatable {
    @inlinable
    public static func == (left: Self, right: Self) -> Bool {
        precondition(left._stamp == right._stamp, "Indices from different dictionary values aren't comparable")
        return left._rank == right._rank
    }
}

extension TreeDictionary.Index: Comparable {
    @inlinable
    public static func < (left: Self, right: Self) -> Bool {
        precondition(left._stamp == right._stamp, "Indices from different dictionary values aren't comparable")
        return left._rank < right._rank
    }
}

extension TreeDictionary.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_rank)
    }
}

#if !$Embedded
    extension TreeDictionary.Index: CustomStringConvertible {
        public var description: Swift::String {
            _location.description
        }
    }

    extension TreeDictionary.Index: CustomDebugStringConvertible {
        public var debugDescription: Swift::String {
            description
        }
    }
#endif
