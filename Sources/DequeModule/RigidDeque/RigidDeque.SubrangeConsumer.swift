// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if UnstableContainersPreview
    public import SpanPreview
#endif
#if UnstableContainersPreview
    public import InternalCollectionsUtilities
#endif

extension RigidDeque where Element: ~Copyable {
    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func consumeSubrange(
            _ subrange: Range<Index>,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) -> Index {
            _checkValidBounds(subrange)
            _handle.uncheckedConsume(offsets: subrange, with: consumer)
            return subrange.lowerBound
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        @discardableResult
        public mutating func consumeSubrange<R: RangeExpression<Index>>(
            _ subrange: R,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) -> Index {
            consumeSubrange(subrange.relative(to: indices), consumingWith: consumer)
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func consumeAll(
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            consumeSubrange(indices, consumingWith: consumer)
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func consumeLast(
            _ n: Int,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            precondition(
                n >= 0 && n <= self.count,
                "Count of elements to consume is out of bounds"
            )
            consumeSubrange(self.count &- n..<self.count, consumingWith: consumer)
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func consumeFirst(
            _ n: Int,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            precondition(
                n >= 0 && n <= self.count,
                "Count of elements to consume is out of bounds"
            )
            consumeSubrange(0..<n, consumingWith: consumer)
        }
    #endif
}

#if UnstableContainersPreview
    extension RigidDeque where Element: ~Copyable {
        @_alwaysEmitIntoClient
        @inline(__always)
        @_lifetime(&self)
        public mutating func consumeSubrange(
            _ subrange: Range<Index>
        ) -> SubrangeConsumer {
            SubrangeConsumer(_base: &self, offsetRange: subrange)
        }
    }

    extension RigidDeque where Element: ~Copyable {
        @usableFromInline internal typealias _Element = Element

        @frozen
        @safe
        public struct SubrangeConsumer: ~Copyable, ~Escapable {
            @usableFromInline
            @unsafe
            internal var _base: _MutableRef<RigidDeque>

            @usableFromInline
            @unsafe
            internal var _offsetRange: Range<Int>

            @usableFromInline
            @unsafe
            internal var _buffer1: UnsafeMutableBufferPointer<_Element>

            @usableFromInline
            @unsafe
            internal var _buffer2: UnsafeMutableBufferPointer<_Element>

            @_alwaysEmitIntoClient
            @inline(__always)
            @safe
            @_lifetime(&_base)
            internal init(_base: inout RigidDeque, offsetRange: Range<Int>) {
                _base._checkValidBounds(offsetRange)
                let runs = unsafe _base._handle._runs(forOffsets: offsetRange)
                unsafe self._buffer1 = runs.first
                unsafe self._buffer2 = runs.second
                unsafe self._base = _MutableRef(&_base)
                unsafe self._offsetRange = offsetRange
            }

            @inlinable
            deinit {
                unsafe self._buffer1._deinitializeElements()
                unsafe self._buffer2._deinitializeElements()
                unsafe self._base._pointer.pointee._handle.closeGap(offsets: self._offsetRange)
            }
        }
    }

    extension RigidDeque.SubrangeConsumer where Element: ~Copyable {
        public typealias Index = Int

        @inlinable
        public var count: Int {
            unsafe _buffer1.count + _buffer2.count
        }

        @inlinable
        @_lifetime(&self)
        @_lifetime(self: copy self)
        public mutating func drainNext(maxCount: Int) -> InputSpan<Element> {
            if unsafe _buffer1.isEmpty {
                if unsafe _buffer2.isEmpty {
                    return .init()
                }
                unsafe swap(&_buffer1, &_buffer2)
            }
            let buffer = unsafe _buffer1._trim(first: maxCount)
            return unsafe _overrideLifetime(
                InputSpan(buffer: buffer, initializedCount: buffer.count),
                mutating: &self
            )
        }

        @inlinable
        public consuming func finalize() -> Int {
            unsafe _offsetRange.lowerBound
        }
    }
#endif
