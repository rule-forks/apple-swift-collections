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

public import Index
public import Memory
public import Storage

extension TrailingArray where Header: ~Copyable {
    @inlinable
    internal static func _count(_ header: borrowing Header) -> Index<Element>.Count {
        Index<Element>.Count(UInt(header.trailingCount))
    }

    @inlinable
    internal var _headerAddress: UnsafeMutablePointer<Header> {
        unsafe UnsafeMutableRawPointer(_base.base).assumingMemoryBound(to: Header.self)
    }

    @inlinable
    internal var _rawElements: UnsafeMutableBufferPointer<Element> {
        unsafe Self._elements(after: _headerAddress)
    }

    @inlinable
    internal mutating func _restate() {
        let count = Self._count(_base.header)
        unsafe _base.restate(count: count)
    }

    @inlinable
    internal static func _elements(
        after pointer: UnsafeMutablePointer<Header>
    ) -> UnsafeMutableBufferPointer<Element> {
        unsafe UnsafeMutableBufferPointer(
            start: UnsafeMutableRawPointer(pointer.advanced(by: 1))
                .assumingMemoryBound(to: Element.self),
            count: pointer.pointee.trailingCount
        )
    }

    @inlinable
    internal static func _initializeTrailingElements<E>(
        after pointer: UnsafeMutablePointer<Header>,
        initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) {
        let elements = unsafe _elements(after: pointer)
        var output = unsafe OutputSpan(buffer: elements, initializedCount: 0)
        try initializer(&output)
        let initialized = unsafe output.finalize(for: elements)
        precondition(
            elements.count == initialized,
            "TrailingArray initialization underflow"
        )
    }

    @inlinable
    internal static func _allocate(for header: borrowing Header) -> UnsafeMutableRawPointer {
        let (bytes, alignment) = _allocationSize(header: header)
        return UnsafeMutableRawPointer.allocate(byteCount: bytes, alignment: alignment)
    }

    @inlinable
    internal static func _allocationSize(header: borrowing Header) -> (size: Int, alignment: Int) {
        let bytes = MemoryLayout<Header>.stride + MemoryLayout<Element>.stride * header.trailingCount
        let headerAlignment = MemoryLayout<Header>.alignment
        let elementAlignment = MemoryLayout<Element>.alignment
        if elementAlignment <= headerAlignment {
            return (bytes, headerAlignment)
        }
        return (bytes + elementAlignment - headerAlignment, elementAlignment)
    }

    @inlinable
    internal static func _headerPointer(
        fromStorage storage: UnsafeMutableRawPointer
    ) -> UnsafeMutablePointer<Header> {
        if MemoryLayout<Element>.alignment <= MemoryLayout<Header>.alignment {
            return unsafe storage.assumingMemoryBound(to: Header.self)
        }
        return unsafe storage.advanced(by: MemoryLayout<Header>.stride)
            .alignedUp(for: Element.self)
            .advanced(by: -MemoryLayout<Header>.stride)
            .assumingMemoryBound(to: Header.self)
    }
}
