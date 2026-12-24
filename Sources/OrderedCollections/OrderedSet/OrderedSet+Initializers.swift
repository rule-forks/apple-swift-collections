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

extension OrderedSet {
    @inlinable
    @inline(__always)
    public init(uncheckedUniqueElements elements: some Swift.Sequence<Element>) {
        let elements = ContiguousArray<Element>(elements)
        let members = _Members(elements)
        #if DEBUG
            precondition(
                members.count == elements.count,
                "Duplicate elements found in input"
            )
        #endif
        self.init(_uniqueElements: members)
        _checkInvariants()
    }
}

extension OrderedSet {
    @inlinable
    public init(_ elements: some Swift.Sequence<Element>) {
        if let elements = _specialize(elements, for: Self.self) {
            self = elements
            return
        }
        #if !$Embedded
            if elements is any _UniqueCollection {
                self.init(uncheckedUniqueElements: elements)
                return
            }
        #endif

        self.init(minimumCapacity: elements.underestimatedCount)
        append(contentsOf: elements)
    }

    @inlinable
    public init(_ elements: Self) {
        self = elements
    }

    @inlinable
    public init(_ elements: SubSequence) {
        self.init(uncheckedUniqueElements: elements._slice)
    }

    @inlinable
    public init(_ elements: Set<Element>) {
        self.init(uncheckedUniqueElements: elements)
    }

    @inlinable
    public init<Value>(_ elements: Dictionary<Element, Value>.Keys) {
        self.init(_uniqueElements: _Members(elements))
        _checkInvariants()
    }

    @inlinable
    public init(_ elements: some RandomAccessCollection<Element>) {
        let (members, firstDupe) = _Members._building(
            untilFirstDuplicateIn: elements
        )
        self.init(_uniqueElements: members, capacityFor: elements.count)
        self.append(contentsOf: elements[firstDupe...])
    }
}
