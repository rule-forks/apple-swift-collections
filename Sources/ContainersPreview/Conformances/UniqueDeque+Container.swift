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

#if COLLECTIONS_FOUNDATION_TOOLCHAIN_MODULE
    import _FoundationCollections
#elseif COLLECTIONS_SINGLE_MODULE
    import Collections
#else
    import InternalCollectionsUtilities
    import DequeModule
#endif

#if compiler(>=6.4) && UnstableContainersPreview

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: Container where Element: ~Copyable {
        @_alwaysEmitIntoClient
        @_lifetime(borrow self)
        public func makeBorrowingIterator(
            from start: Index,
            to end: Index
        ) -> BorrowingIterator {
            _storage.makeBorrowingIterator(from: start, to: end)
        }

        @_alwaysEmitIntoClient
        public func currentIndex(of iterator: inout BorrowingIterator) -> Index {
            _storage.currentIndex(of: &iterator)
        }
    }

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: BidirectionalContainer where Element: ~Copyable {}

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: RandomAccessContainer where Element: ~Copyable {}

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: MutableContainer where Element: ~Copyable {}

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: DrainableContainer where Element: ~Copyable {}

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: RangeReplaceableContainer where Element: ~Copyable {}

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque: DynamicContainer where Element: ~Copyable {}

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque where Element: ~Copyable {
        @_alwaysEmitIntoClient
        @inline(__always)
        @discardableResult
        public mutating func prepend<
            E: Swift.Error,
            P: Producer<Element, E> & ~Copyable & ~Escapable
        >(
            addingCount newItemCount: Int,
            from producer: inout P
        ) throws(E) -> Range<Int>
        where P.Element: ~Copyable {
            _ensureFreeCapacity(newItemCount)
            return try _storage._handle.uncheckedPrepend(
                addingCount: newItemCount
            ) { target throws(E) in
                try producer.generate(into: &target)
            }
        }

        @_alwaysEmitIntoClient
        @inline(__always)
        @discardableResult
        public mutating func prepend<
            E: Swift.Error,
            P: Producer<Element, E> & ~Copyable & ~Escapable
        >(
            from producer: consuming P
        ) throws(E) -> Range<Int>
        where P.Element: ~Copyable {
            var done = false
            var added = 0
            while !done {
                let c = Swift.max(producer.underestimatedCount, 1)
                _ensureFreeCapacity(c)
                _ = try _storage._handle.uncheckedInsert(
                    addingCount: freeCapacity,
                    at: added
                ) { target throws(E) in
                    let origCount = target.count
                    defer {
                        let d = target.count - origCount
                        precondition(d >= 0, "Invalid Producer")
                        added &+= d
                    }
                    done = try producer.generate(into: &target) == 0
                }
            }
            return unsafe Range(uncheckedBounds: (0, added))
        }
    }

    @available(SwiftStdlib 6.4, *)
    extension UniqueDeque {
        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func prepend<C: Container<Element> & ~Copyable & ~Escapable>(
            copying items: borrowing C
        ) -> Range<Index> {
            self._prepend(copying: items, exactCount: items.count)
        }

        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func prepend<C: Container<Element> & Swift.Sequence<Element>>(
            copying items: borrowing C
        ) -> Range<Index> {
            self._prepend(copying: items, exactCount: items.count)
        }

        @_alwaysEmitIntoClient
        @discardableResult
        public mutating func prepend<C: Container<Element> & Swift.Collection<Element>>(
            copying items: C
        ) -> Range<Index> {
            self._prepend(copying: items, exactCount: items.count)
        }
    }

#endif
