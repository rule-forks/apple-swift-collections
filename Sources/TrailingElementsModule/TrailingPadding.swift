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
public import Storage

@frozen
@safe
public struct TrailingPadding<Header: ~Copyable>: ~Copyable {
    @usableFromInline
    internal var _base: Storage<Memory.Heap>.Headed<Header, UInt8>

    @inlinable
    @unsafe
    public init(consuming pointer: UnsafeMutablePointer<Header>) {
        unsafe _base = Storage<Memory.Heap>.Headed(
            adopting: Memory.Heap(
                adopting: UnsafeMutableRawPointer(pointer),
                capacity: Memory.Address.Count(UInt(MemoryLayout<Header>.size))
            ),
            count: .zero
        )
    }
}

extension TrailingPadding where Header: ~Copyable {
    @inlinable
    public init(header: consuming Header, totalSize size: Int) {
        precondition(
            size >= MemoryLayout<Header>.size,
            "must allocate enough storage for the underlying stored type"
        )
        let pointer =
            unsafe UnsafeMutableRawPointer
            .allocate(byteCount: size, alignment: MemoryLayout<Header>.alignment)
            .assumingMemoryBound(to: Header.self)
        unsafe pointer.initialize(to: header)
        unsafe self.init(consuming: pointer)
    }

    @inlinable
    public var header: Header {
        _read {
            yield _base.header
        }

        _modify {
            yield &_base.header
        }
    }

    @inlinable
    @unsafe
    public func withUnsafeMutablePointerToHeader<R: ~Copyable, E>(
        _ body: (UnsafeMutablePointer<Header>) throws(E) -> R
    ) throws(E) -> R {
        return unsafe try body(
            UnsafeMutableRawPointer(_base.base).assumingMemoryBound(to: Header.self)
        )
    }

    @inlinable
    @unsafe
    public consuming func leakStorage() -> UnsafeMutablePointer<Header> {
        let memory = unsafe _base.take()
        return unsafe memory.take().base.assumingMemoryBound(to: Header.self)
    }
}

// SAFETY: the value is the one owner of its memory, so the header moves with it.
extension TrailingPadding: @unchecked Sendable
where Header: Sendable, Header: ~Copyable {}

extension TrailingPadding where Header: Copyable {
    @inlinable
    public static func withTemporaryValue<R: ~Copyable, E>(
        header: Header,
        totalSize size: Int,
        body: (inout TrailingPadding<Header>) throws(E) -> R
    ) throws(E) -> R {
        precondition(
            size >= MemoryLayout<Header>.size,
            "must allocate enough storage for the underlying stored type"
        )

        return try withUnsafeTemporaryAllocation(
            byteCount: size,
            alignment: MemoryLayout<Header>.alignment
        ) { buffer throws(E) in
            guard let address = buffer.baseAddress else {
                preconditionFailure("a temporary allocation has an address")
            }
            let pointer = unsafe address.assumingMemoryBound(to: Header.self)
            unsafe pointer.initialize(to: header)
            var padding = unsafe TrailingPadding(consuming: pointer)
            do throws(E) {
                let result = try body(&padding)
                unsafe padding.leakStorage().deinitialize(count: 1)
                return result
            } catch {
                unsafe padding.leakStorage().deinitialize(count: 1)
                throw error
            }
        }
    }
}
