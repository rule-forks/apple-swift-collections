// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2021 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//
// Changed by rule.codes: what no module uses any more is taken out.

@frozen
@usableFromInline
@unsafe
package struct _UnsafeBitSet {
    @usableFromInline
    package let _words: UnsafeBufferPointer<_Word>

    #if DEBUG
        @usableFromInline
        @safe
        internal let _mutable: Bool
    #endif

    @inlinable
    @inline(__always)
    package init(
        words: UnsafeBufferPointer<_Word>,
        mutable: Bool
    ) {
        assert(unsafe words.baseAddress != nil)
        unsafe self._words = words
        #if DEBUG
            self._mutable = mutable
        #endif
    }

    @inlinable
    @inline(__always)
    package init(
        words: UnsafeMutableBufferPointer<_Word>,
        mutable: Bool
    ) {
        unsafe self.init(words: UnsafeBufferPointer(words), mutable: mutable)
    }
}

extension _UnsafeBitSet {
    @inlinable
    @inline(__always)
    @safe
    package var wordCount: Int {
        unsafe _words.count
    }
}

extension _UnsafeBitSet {
    @inlinable
    @inline(__always)
    package static func withTemporaryBitSet<R>(
        capacity: Int,
        run body: (inout _UnsafeBitSet) throws -> R
    ) rethrows -> R {
        let wordCount = _UnsafeBitSet.wordCount(forCapacity: UInt(capacity))
        return unsafe try withTemporaryBitSet(wordCount: wordCount, run: body)
    }

    @inlinable
    @inline(__always)
    package static func withTemporaryBitSet<R>(
        wordCount: Int,
        run body: (inout Self) throws -> R
    ) rethrows -> R {
        var result: R?
        unsafe try _withTemporaryBitSet(wordCount: wordCount) { bitset in
            result = unsafe try body(&bitset)
        }
        guard let result else { preconditionFailure("The body did not run.") }
        return result
    }

    @inline(never)
    @usableFromInline
    internal static func _withTemporaryBitSet(
        wordCount: Int,
        run body: (inout Self) throws -> Void
    ) rethrows {
        unsafe try _withTemporaryUninitializedBitSet(wordCount: wordCount) { handle in
            unsafe handle._mutableWords.initialize(repeating: .empty)
            unsafe try body(&handle)
        }
    }

    internal static func _withTemporaryUninitializedBitSet(
        wordCount: Int,
        run body: (inout Self) throws -> Void
    ) rethrows {
        assert(wordCount >= 0)
        return try _withUnsafeTemporaryAllocation(
            of: _Word.self,
            capacity: wordCount
        ) { words in
            var bitset = unsafe Self(words: words, mutable: true)
            return unsafe try body(&bitset)
        }
    }
}

extension _UnsafeBitSet {
    @_effects(readnone)
    @inlinable @inline(__always)
    @safe
    package static func wordCount(forCapacity capacity: UInt) -> Int {
        _Word.wordCount(forBitCount: capacity)
    }

    @inlinable @inline(__always)
    @safe
    package var capacity: UInt {
        UInt(wordCount &* _Word.capacity)
    }

    @inlinable @inline(__always)
    @safe
    internal func isWithinBounds(_ element: UInt) -> Bool {
        element < capacity
    }

    @_effects(releasenone)
    @inline(__always)
    @usableFromInline
    package func contains(_ element: UInt) -> Bool {
        let (word, bit) = Index(element).split
        guard word < wordCount else { return false }
        return unsafe _words[word].contains(bit)
    }

    @_effects(releasenone)
    @usableFromInline
    @discardableResult
    package mutating func insert(_ element: UInt) -> Bool {
        ensureMutable()
        assert(isWithinBounds(element))
        let index = Index(element)
        return unsafe _mutableWords[index.word].insert(index.bit)
    }

    @_effects(releasenone)
    @usableFromInline
    @discardableResult
    package mutating func remove(_ element: UInt) -> Bool {
        ensureMutable()
        let index = Index(element)
        if unsafe index.word >= _words.count { return false }
        return unsafe _mutableWords[index.word].remove(index.bit)
    }

    @_effects(releasenone)
    @usableFromInline
    package mutating func insertAll(upTo max: UInt) {
        assert(max <= capacity)
        guard max > 0 else { return }
        let (w, b) = Index(max).split
        for i in 0..<w {
            unsafe _mutableWords[i] = .allBits
        }
        if b > 0 {
            unsafe _mutableWords[w].insertAll(upTo: b)
        }
    }

    @_alwaysEmitIntoClient
    @usableFromInline
    @inline(__always)
    @discardableResult
    package mutating func insert(_ element: Int) -> Bool {
        precondition(element >= 0)
        return unsafe insert(UInt(bitPattern: element))
    }

    @_alwaysEmitIntoClient
    @usableFromInline
    @inline(__always)
    @discardableResult
    package mutating func remove(_ element: Int) -> Bool {
        guard element >= 0 else { return false }
        return unsafe remove(UInt(bitPattern: element))
    }

    @_alwaysEmitIntoClient
    @usableFromInline
    @inline(__always)
    package mutating func insertAll(upTo max: Int) {
        precondition(max >= 0)
        return unsafe insertAll(upTo: UInt(bitPattern: max))
    }
}

extension _UnsafeBitSet: @unsafe Swift.Sequence {
    @usableFromInline
    package typealias Element = UInt

    @inlinable
    @inline(__always)
    package var underestimatedCount: Int {
        unsafe count
    }

    @inlinable
    @inline(__always)
    package func makeIterator() -> Iterator {
        return unsafe Iterator(self)
    }
}

extension _UnsafeBitSet {
    @inlinable
    package var count: Int {
        assert(unsafe _words.count <= Int.max / _Word.capacity)
        return unsafe _words.reduce(0) { $0 &+ $1.count }
    }
}

extension _UnsafeBitSet {

    @inlinable
    @inline(__always)
    @safe
    package func ensureMutable() {
        #if DEBUG
            assert(_mutable)
        #endif
    }

    @inlinable
    @inline(__always)
    package var _mutableWords: UnsafeMutableBufferPointer<_Word> {
        ensureMutable()
        return unsafe UnsafeMutableBufferPointer(mutating: _words)
    }
}
