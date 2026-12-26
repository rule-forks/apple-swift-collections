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

public import Heap_Double_Ended
public import Index
public import Ownership

@frozen
public struct Heap<Element: Swift::Comparable> {

    @usableFromInline
    internal var _base: Ownership.Box<Base>

    @inlinable
    internal init(_base: consuming Base) {
        self._base = Ownership.Box(heap: _base)
    }

    @inlinable
    public init() {
        self.init(minimumCapacity: 0)
    }
}

extension Heap: Sendable where Element: Sendable {}

extension Heap {
    @inlinable
    public var isEmpty: Bool {
        _base.value.isEmpty
    }

    @inlinable
    public var count: Int {
        Int(clamping: _base.value.count)
    }

    @inlinable
    public var unordered: [Element] {
        var elements: [Element] = []
        elements.reserveCapacity(count)
        _base.value.forEach { elements.append(copy $0) }
        return elements
    }

    @inlinable
    public init(minimumCapacity: Int) {
        self.init(_base: Base(minimumCapacity: Index<Element>.Count(UInt(minimumCapacity))))
    }

    @inlinable
    public mutating func reserveCapacity(_ minimumCapacity: Int) {
        _base.value.reserve(minimum: Index<Element>.Count(UInt(minimumCapacity)))
    }

    @inlinable
    public mutating func insert(_ element: Element) {
        _base.value.push(element)
    }

    @inlinable
    public var min: Element? {
        isEmpty ? nil : _base.value.min
    }

    @inlinable
    public var max: Element? {
        isEmpty ? nil : _base.value.max
    }

    @inlinable
    public mutating func popMin() -> Element? {
        _base.value.pop(from: .front)
    }

    @inlinable
    public mutating func popMax() -> Element? {
        _base.value.pop(from: .back)
    }

    @inlinable
    @discardableResult
    public mutating func removeMin() -> Element {
        guard let removed = popMin() else { preconditionFailure("No element to remove") }
        return removed
    }

    @inlinable
    @discardableResult
    public mutating func removeMax() -> Element {
        guard let removed = popMax() else { preconditionFailure("No element to remove") }
        return removed
    }

    @inlinable
    @discardableResult
    public mutating func replaceMin(with replacement: Element) -> Element {
        precondition(!isEmpty, "No element to replace")
        return _base.value.replace(at: .front, with: replacement)
    }

    @inlinable
    public mutating func removeAll(
        where shouldBeRemoved: (Element) throws -> Bool
    ) rethrows {
        try _base.value.removeAll { element in try shouldBeRemoved(copy element) }
    }

    @inlinable
    @discardableResult
    public mutating func replaceMax(with replacement: Element) -> Element {
        precondition(!isEmpty, "No element to replace")
        return _base.value.replace(at: .back, with: replacement)
    }
}

extension Heap {
    @inlinable
    public init(_ elements: some Swift::Sequence<Element>) {
        self.init(_base: Base(elements))
    }

    @inlinable
    public mutating func insert(
        contentsOf newElements: some Swift::Sequence<Element>
    ) {
        _base.value.push(contentsOf: newElements)
    }
}

extension Ownership.Box where Value: ~Copyable {
    @inlinable
    internal init<Element: Swift::Comparable>(heap: consuming Value) where Value == Heap::Heap<Element>.DoubleEnded {
        self.init(heap, strategy: HeapModule::Heap<Element>.Cloning.self)
    }
}

extension Heap {
    @usableFromInline
    internal typealias Base = Heap::Heap<Element>.DoubleEnded
}
