// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2024 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//
// Changed by rule-forks from the original. The changes are in the history of this repository.

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
    import SpanPreview
#endif

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    @inlinable
    public mutating func append(_ item: consuming Element) {
        _ensureFreeCapacity(1)
        _storage.append(item)
    }
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append<E: Swift.Error>(
        addingCount newItemCount: Int,
        initializingWith initializer: (inout OutputSpan<Element>) throws(E) -> Void
    ) throws(E) -> Range<Int> {
        _ensureFreeCapacity(newItemCount)
        return try _storage.append(
            addingCount: newItemCount,
            initializingWith: initializer
        )
    }
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(
        moving items: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        _ensureFreeCapacity(items.count)
        return unsafe _storage.append(moving: items)
    }

    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func append(
            moving items: inout InputSpan<Element>
        ) -> Range<Int> {
            _ensureFreeCapacity(items.count)
            return _storage.append(moving: &items)
        }
    #endif

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(
        moving items: inout OutputSpan<Element>
    ) -> Range<Int> {
        _ensureFreeCapacity(items.count)
        return unsafe items.withUnsafeMutableBufferPointer { buffer, count in
            let source = unsafe buffer._extracting(first: count)
            count = 0
            return unsafe _storage.append(moving: source)
        }
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(
        moving items: inout RigidArray<Element>
    ) -> Range<Int> {
        _ensureFreeCapacity(items.count)
        return items.edit { source in
            unsafe source.withUnsafeMutableBufferPointer { buffer, count in
                let extracted = unsafe buffer._extracting(first: count)
                count = 0
                return unsafe _storage.append(moving: extracted)
            }
        }
    }
}

@available(SwiftStdlib 5.0, *)
extension UniqueArray {
    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(
        copying newElements: UnsafeBufferPointer<Element>
    ) -> Range<Int> {
        _ensureFreeCapacity(newElements.count)
        return unsafe _storage.append(copying: newElements)
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(
        copying newElements: UnsafeMutableBufferPointer<Element>
    ) -> Range<Int> {
        unsafe self.append(copying: UnsafeBufferPointer(newElements))
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public mutating func append(copying newElements: Span<Element>) -> Range<Int> {
        _ensureFreeCapacity(newElements.count)
        return newElements.withUnsafeBufferPointer { source in
            unsafe _storage.append(copying: source)
        }
    }

    #if compiler(>=6.4)
        @available(SwiftStdlib 6.4, *)
        @inlinable
        package mutating func _append<
            Source: Iterable & ~Copyable & ~Escapable
        >(
            copying newElements: borrowing Source
        ) throws(Source.Failure)
        where Source.Element == Element {
            _ensureFreeCapacity(newElements.underestimatedCount)
            var it = newElements.makeBorrowingIterator()
            while true {
                let span = try it.nextSpan()
                if span.isEmpty { break }
                _ensureFreeCapacity(span.count)
                span.withUnsafeBufferPointer { source in
                    _ = unsafe _storage.append(copying: source)
                }
            }
        }
    #endif

    #if compiler(>=6.4)
        @available(SwiftStdlib 6.4, *)
        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func append<
            Source: Iterable & ~Copyable & ~Escapable
        >(
            copying newElements: borrowing Source
        ) throws(Source.Failure)
        where Source.Element == Element {
            try self._append(copying: newElements)
        }

    #endif

    @_alwaysEmitIntoClient
    public mutating func append(copying newElements: some Swift.Sequence<Element>) {
        let done: Void? = newElements.withContiguousStorageIfAvailable { buffer in
            _ensureFreeCapacity(buffer.count)
            _ = unsafe _storage.append(copying: buffer)
            return
        }
        if done != nil { return }

        _ensureFreeCapacity(newElements.underestimatedCount)
        var it = _storage._append(prefixOf: newElements)
        while let item = it.next() {
            self.append(item)
        }
    }

    #if compiler(>=6.4)
        @available(SwiftStdlib 6.4, *)
        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func append<
            Source: Iterable & Swift.Sequence<Element>
        >(
            copying newElements: Source
        ) throws(Source.Failure)
        where Source.Element == Element {
            try self._append(copying: newElements)
        }
    #endif
}
