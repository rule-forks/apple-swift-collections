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

import Buffer
import Buffer_Linear
import Cardinal
import Index
import InternalCollectionsUtilities
import Memory
import Ordinal
import SpanPreview
import Storage
import Tagged

#if UnstableContainersPreview
    extension RigidArray where Element: ~Copyable {
        @_lifetime(&self)
        public mutating func _consumeAll() -> InputSpan<Element> {
            let buffer = unsafe _items(in: indices)
            unsafe _buffer.close(emptied: Self._slots(indices))
            let result = unsafe InputSpan(
                buffer: buffer,
                initializedCount: buffer.count
            )
            return unsafe _overrideLifetime(result, mutating: &self)
        }

        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func consumeSubrange(
            _ subrange: Range<Int>,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) -> Index {
            _checkValidBounds(subrange)
            guard !subrange.isEmpty else {
                var span = InputSpan<Element>()
                consumer(&span)
                return subrange.lowerBound
            }
            let buffer = unsafe _items(in: subrange)
            var span = unsafe InputSpan(buffer: buffer, initializedCount: buffer.count)

            consumer(&span)
            _ = consume span

            unsafe _buffer.close(emptied: Self._slots(subrange))
            return subrange.lowerBound
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        @discardableResult
        public mutating func consumeSubrange<R: RangeExpression<Index>>(
            _ subrange: R,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) -> Int {
            consumeSubrange(subrange.relative(to: indices), consumingWith: consumer)
        }

        @_alwaysEmitIntoClient
        public mutating func consumeAll(
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            self.consumeSubrange(self.indices, consumingWith: consumer)
        }

        @inline(__always)
        @_alwaysEmitIntoClient
        public mutating func consumeLast(
            _ n: Int,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            precondition(
                n >= 0 && n <= self.count,
                "Count of elements to consume is out of bounds"
            )
            self.consumeSubrange(self.count &- n..<self.count, consumingWith: consumer)
        }
    }
#endif

#if UnstableContainersPreview
    extension RigidArray where Element: ~Copyable {
        @_alwaysEmitIntoClient
        @inline(always)
        @_lifetime(&self)
        public mutating func consumeSubrange(
            _ subrange: Range<Index>
        ) -> SubrangeConsumer {
            SubrangeConsumer(_base: &self, offsetRange: subrange)
        }
    }

    extension RigidArray where Element: ~Copyable {
        @frozen
        @safe
        public struct SubrangeConsumer: ~Copyable, ~Escapable {
            @usableFromInline
            @unsafe
            internal var _base: _MutableRef<RigidArray>

            @usableFromInline
            @unsafe
            internal var _offsetRange: Range<Int>

            @usableFromInline
            @unsafe
            internal var _remainder: UnsafeMutableBufferPointer<Element>

            @_alwaysEmitIntoClient
            @inline(__always)
            @_lifetime(&_base)
            internal init(_base: inout RigidArray, offsetRange: Range<Int>) {
                _base._checkValidBounds(offsetRange)
                unsafe self._remainder = _base._items(in: offsetRange)
                unsafe self._base = _MutableRef(&_base)
                unsafe self._offsetRange = offsetRange
            }

            @inlinable
            deinit {
                unsafe self._remainder._deinitializeElements()

                unsafe self._base._pointer.pointee._buffer.close(emptied: RigidArray._slots(_offsetRange))
            }
        }
    }

    extension RigidArray.SubrangeConsumer where Element: ~Copyable {
        public typealias Index = Int

        @inlinable
        public var count: Int {
            unsafe _remainder.count
        }

        @inlinable
        @_lifetime(&self)
        @_lifetime(self: copy self)
        public mutating func drainNext(maxCount: Int) -> InputSpan<Element> {
            if unsafe _remainder.isEmpty {
                return .init()
            }
            let buffer = unsafe _remainder._trim(first: maxCount)
            return unsafe _overrideLifetime(
                InputSpan(buffer: buffer, initializedCount: buffer.count),
                mutating: &self
            )
        }

        @inlinable
        public consuming func finalize() -> Index {
            unsafe _offsetRange.lowerBound
        }
    }
#endif
