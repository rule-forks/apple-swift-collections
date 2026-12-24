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

import InternalCollectionsUtilities

#if UnstableContainersPreview
    public import SpanPreview
#endif

extension UniqueDeque where Element: ~Copyable {
    #if UnstableContainersPreview
        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func consumeSubrange(
            _ subrange: Range<Index>,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            _storage.consumeSubrange(subrange, consumingWith: consumer)
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func consumeSubrange<R: RangeExpression<Index>>(
            _ subrange: R,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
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
            _storage.consumeLast(n, consumingWith: consumer)
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        public mutating func consumeFirst(
            _ n: Int,
            consumingWith consumer: (inout InputSpan<Element>) -> Void
        ) {
            _storage.consumeFirst(n, consumingWith: consumer)
        }

    #endif
}

#if UnstableContainersPreview
    extension UniqueDeque where Element: ~Copyable {
        public typealias SubrangeConsumer = RigidDeque<Element>.SubrangeConsumer

        @_alwaysEmitIntoClient
        @inline(__always)
        @_lifetime(&self)
        public mutating func consumeSubrange(
            _ subrange: Range<Index>
        ) -> SubrangeConsumer {
            _storage.consumeSubrange(subrange)
        }
    }
#endif
