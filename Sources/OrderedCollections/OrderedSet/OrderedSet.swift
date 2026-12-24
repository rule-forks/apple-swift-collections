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

#if !COLLECTIONS_SINGLE_MODULE
    public import InternalCollectionsUtilities
#endif

@frozen
public struct OrderedSet<Element> where Element: Hashable {
    @usableFromInline
    internal struct _Bucket {
        @inlinable
        internal init() {}
    }

    @usableFromInline
    internal var _elements: _Members<Element>

    @usableFromInline
    internal var _scale: Int

    @usableFromInline
    internal var _reservedScale: Int

    @usableFromInline
    internal var _bias: Int

    @inlinable
    internal init(_uniqueElements: _Members<Element>, capacityFor count: Int? = nil) {
        self._elements = _uniqueElements
        self._scale = Self._scale(forCapacity: count ?? _uniqueElements.count)
        self._reservedScale = 0
        self._bias = 0
    }
}

extension OrderedSet {
    @inlinable
    public var elements: [Element] {
        get {
            Array(_elements)
        }
        set {
            self = .init(newValue)
        }
        @inline(__always)
        _modify {
            var members = Array(_elements)
            _elements = _Members()
            defer { self = .init(members) }
            yield &members
        }
    }
}

extension OrderedSet {
    @inlinable
    internal var _capacity: Int {
        Self._maximumCapacity(forScale: _scale)
    }

    @inlinable
    internal var _minimumCapacity: Int {
        if _scale == _reservedScale { return 0 }
        return Self._minimumCapacity(forScale: _scale)
    }
}

extension OrderedSet {
    @inlinable
    internal mutating func _resize(scale: Int, reservedScale: Int) {
        let scale = Swift.max(scale, reservedScale)
        if scale != _scale {
            var members = _Members<Element>(
                minimumCapacity: scale == 0 ? _elements.count : Self._maximumCapacity(forScale: scale)
            )
            for element in _elements {
                members.append(element)
            }
            _elements = members
        }
        _scale = scale
        _reservedScale = reservedScale
        _bias = 0
    }

    @inlinable
    internal mutating func _resize() {
        guard _elements.count > Self._maximumUnhashedCount || _reservedScale != 0 else {
            _resize(scale: 0, reservedScale: 0)
            return
        }
        _resize(scale: Self._scale(forCapacity: _elements.count), reservedScale: _reservedScale)
    }
}

extension OrderedSet {
    @inlinable
    internal func _find(_ item: Element) -> (index: Int?, bucket: _Bucket) {
        (_elements.position(of: item), _Bucket())
    }

    @inlinable
    @inline(__always)
    public func firstIndex(of element: Element) -> Int? {
        _find(element).index
    }

    @inlinable
    @inline(__always)
    public func lastIndex(of element: Element) -> Int? {
        _find(element).index
    }
}

extension OrderedSet {
    @inlinable
    @inline(never)
    internal __consuming func _extractSubset(
        using bitset: _UnsafeBitSet,
        count: Int? = nil,
        extraCapacity: Int = 0
    ) -> Self {
        let c = unsafe count ?? bitset.count
        assert(unsafe c == 0 || bitset.max()! <= self.count)
        if c == 0 { return Self(minimumCapacity: extraCapacity) }
        if c == self.count {
            if extraCapacity <= self._capacity - self.count {
                return self
            }
            var copy = self
            copy.reserveCapacity(c + extraCapacity)
            return copy
        }
        var result = Self(minimumCapacity: c + extraCapacity)
        for unsafe offset in unsafe bitset {
            result._appendNew(_elements[Int(bitPattern: offset)])
        }
        assert(result.count == c)
        result._checkInvariants()
        return result
    }
}

extension OrderedSet {
    @inlinable
    @discardableResult
    internal mutating func _removeExistingMember(
        at index: Int,
        in bucket: _Bucket
    ) -> Element {
        guard _elements.count - 1 >= _minimumCapacity else {
            let old = _elements.remove(at: index)
            _resize()
            return old
        }
        defer { _checkInvariants() }
        return _elements.remove(at: index)
    }
}

extension OrderedSet {
    @inlinable
    public func filter(
        _ isIncluded: (Element) throws -> Bool
    ) rethrows -> Self {
        unsafe try _UnsafeBitSet.withTemporaryBitSet(capacity: self.count) { bitset in
            for i in _elements.indices where try isIncluded(_elements[i]) {
                unsafe bitset.insert(i)
            }
            return unsafe self._extractSubset(using: bitset)
        }
    }
}
