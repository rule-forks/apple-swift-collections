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

@frozen
@safe
public struct TrailingArray<Header: TrailingElements>: ~Copyable
where Header: ~Copyable {
    @usableFromInline
    internal var _base: Storage<TrailingAllocation>.Headed<Header, Element>

    @inlinable
    @unsafe
    public init(
        consuming pointer: UnsafeMutablePointer<Header>,
        storage: UnsafeMutableRawPointer
    ) {
        precondition(
            unsafe Self._headerPointer(fromStorage: storage) == pointer,
            "header pointer does not account for the alignment of the elements"
        )
        unsafe _base = Storage<TrailingAllocation>.Headed(
            adopting: TrailingAllocation(header: UnsafeMutableRawPointer(pointer), storage: storage),
            count: Self._count(pointer.pointee),
            offset: Memory.Address.Count(UInt(MemoryLayout<Header>.stride))
        )
    }
}

extension TrailingArray where Header: ~Copyable {
    @inlinable
    internal init(_headerOnly header: consuming Header) {
        let storage = unsafe Self._allocate(for: header)
        let pointer = unsafe Self._headerPointer(fromStorage: storage)
        unsafe pointer.initialize(to: header)
        unsafe self.init(consuming: pointer, storage: storage)
    }

    @inlinable
    public init<E>(
        header: consuming Header,
        initializingTrailingElementsWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) {
        let storage = unsafe Self._allocate(for: header)
        let pointer = unsafe Self._headerPointer(fromStorage: storage)
        unsafe pointer.initialize(to: header)
        do throws(E) {
            try unsafe Self._initializeTrailingElements(after: pointer, initializer: initializer)
        } catch {
            unsafe pointer.deinitialize(count: 1)
            unsafe storage.deallocate()
            throw error
        }
        unsafe self.init(consuming: pointer, storage: storage)
    }

    @inlinable
    public init(header: consuming Header, repeating element: Element) {
        self.init(_headerOnly: header)
        unsafe _rawElements.initialize(repeating: element)
    }

    @inlinable
    @unsafe
    public consuming func leakStorage() -> (
        pointer: UnsafeMutablePointer<Header>,
        storage: UnsafeMutableRawPointer
    ) {
        let allocation = unsafe _base.take()
        let (header, storage) = unsafe allocation.leak()
        return unsafe (header.assumingMemoryBound(to: Header.self), storage)
    }

    @inlinable
    public var header: Header {
        _read {
            yield _base.header
        }

        _modify {
            defer { _restate() }
            yield &_base.header
        }
    }

    @inlinable
    public var count: Int { header.trailingCount }

    @inlinable
    public var startIndex: Int { 0 }

    @inlinable
    public var endIndex: Int { count }

    @inlinable
    public var indices: Range<Int> { 0..<count }

    @inlinable
    public subscript(index: Int) -> Element {
        get {
            precondition(index >= 0 && index < count)
            return _base.span[index]
        }

        set {
            precondition(index >= 0 && index < count)
            var elements = _base.mutableSpan
            elements[index] = newValue
        }
    }

    @inlinable
    public var elements: Span<Element> {
        @_lifetime(borrow self)
        get {
            _base.span
        }
    }

    @inlinable
    public var mutableElements: MutableSpan<Element> {
        @_lifetime(&self)
        mutating get {
            _base.mutableSpan
        }
    }

    @inlinable
    @unsafe
    public mutating func withUnsafeMutablePointerToHeader<E, R: ~Copyable>(
        _ body: (UnsafeMutablePointer<Header>) throws(E) -> R
    ) throws(E) -> R {
        defer { _restate() }
        return unsafe try body(_headerAddress)
    }

    @inlinable
    @unsafe
    public mutating func withUnsafeMutablePointerToElements<E, R: ~Copyable>(
        _ body: (UnsafeMutableBufferPointer<Element>) throws(E) -> R
    ) throws(E) -> R {
        return unsafe try body(_rawElements)
    }

    @inlinable
    @unsafe
    public mutating func withUnsafeMutablePointers<E, R: ~Copyable>(
        _ body: (UnsafeMutablePointer<Header>, UnsafeMutableBufferPointer<Element>) throws(E) -> R
    ) throws(E) -> R {
        defer { _restate() }
        return unsafe try body(_headerAddress, _rawElements)
    }
}

extension TrailingArray where Header: ~Copyable {
    public typealias Element = Header.Element
}
