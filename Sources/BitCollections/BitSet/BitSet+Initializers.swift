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

// Changed by rule-forks from the original. The changes are in the history of this repository.

import Bit_Vector
import Bitset

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension BitSet {
    public init() {
        self.init(_base: Bitset())
    }

    @usableFromInline
    init(_words: some Swift.Sequence<UInt>) {
        self.init(_base: Bitset(words: _words))
    }

    @inlinable
    public init(words: some Swift.Sequence<UInt>) {
        self.init(_words: words)
    }

    @inlinable
    public init(bitPattern x: some BinaryInteger) {
        var words = Array(x.words)
        let extraBits = x.bitWidth % UInt.bitWidth
        if extraBits != 0, !words.isEmpty {
            words[words.count - 1] &= (1 &<< UInt(extraBits)) &- 1
        }
        self.init(words: words)
    }

    public init(_ array: BitArray) {
        self.init(_words: array._base.words)
    }

    @inlinable
    public init(
        _ elements: __owned some Swift.Sequence<Int>
    ) {
        if let elements = _specialize(elements, for: BitSet.self) {
            self = elements
            return
        }
        if let elements = _specialize(elements, for: BitSet.Counted.self) {
            self = elements._bits
            return
        }
        self.init()
        for value in elements {
            self.insert(value)
        }
    }

    @inlinable
    internal init(
        _validMembersOf elements: __owned some Swift.Sequence<Int>
    ) {
        if let elements = _specialize(elements, for: BitSet.self) {
            self = elements
            return
        }
        if let elements = _specialize(elements, for: BitSet.Counted.self) {
            self = elements._bits
            return
        }
        if let elements = _specialize(elements, for: Range<Int>.self) {
            let r = elements
            self.init(_range: r._clampedToUInt())
            return
        }
        self.init()
        for value in elements {
            guard let value = UInt(exactly: value) else { continue }
            self._insert(value)
        }
    }
}

extension BitSet {
    public init(_ range: Range<Int>) {
        guard let range = range._toUInt() else {
            preconditionFailure("BitSet can only hold nonnegative integers")
        }
        self.init(_range: range)
    }

    @usableFromInline
    internal init(_range range: Range<UInt>) {
        var base = Bitset()
        base.formUnion(Self._ordinals(range))
        self.init(_base: base)
    }
}
