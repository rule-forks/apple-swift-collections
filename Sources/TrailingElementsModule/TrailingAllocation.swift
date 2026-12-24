// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Memory

@frozen
@usableFromInline
@safe
internal struct TrailingAllocation: ~Copyable {
    @usableFromInline
    internal let _header: UnsafeMutableRawPointer

    @usableFromInline
    internal let _storage: UnsafeMutableRawPointer

    @inlinable
    internal init(header: UnsafeMutableRawPointer, storage: UnsafeMutableRawPointer) {
        unsafe _header = header
        unsafe _storage = storage
    }

    @inlinable
    deinit {
        unsafe _storage.deallocate()
    }
}

extension TrailingAllocation: Memory.Region {
    @inlinable
    internal var base: Memory.Address {
        unsafe Memory.Address(_header)
    }

    @inlinable
    internal var capacity: Memory.Address.Count {
        Memory.Address.Count(UInt(Int.max))
    }
}

extension TrailingAllocation {
    @inlinable
    internal consuming func leak() -> (header: UnsafeMutableRawPointer, storage: UnsafeMutableRawPointer) {
        let result = unsafe (_header, _storage)
        discard self
        return unsafe result
    }
}
