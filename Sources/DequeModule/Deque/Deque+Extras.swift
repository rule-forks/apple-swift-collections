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

public import Ownership

extension Deque {
    @inlinable
    @unsafe
    public init(
        unsafeUninitializedCapacity capacity: Int,
        initializingWith initializer:
            (inout UnsafeMutableBufferPointer<Element>, inout Int) throws -> Void
    ) rethrows {
        var storage = UniqueDeque<Element>(minimumCapacity: capacity)
        if capacity == 0 {
            var count = 0
            _ = unsafe try storage._storage._handle.withContiguousMutableElements { buffer in
                unsafe try initializer(&buffer, &count)
            }
            precondition(count == 0, "Initialized count set to greater than specified capacity")
        }
        try storage.append(addingCount: capacity) { target in
            unsafe try target.withUnsafeMutableBufferPointer { original, count in
                var buffer = unsafe original
                defer {
                    precondition(count <= capacity, "Initialized count set to greater than specified capacity")
                    precondition(
                        unsafe buffer.baseAddress == original.baseAddress && buffer.count == original.count,
                        "Initializer relocated Deque storage"
                    )
                }
                unsafe try initializer(&buffer, &count)
            }
        }
        self.init(_storage: storage)
    }
}

extension Deque {
    @inlinable
    public mutating func popFirst() -> Element? {
        guard !isEmpty else { return nil }
        return _storage.value.popFirst()
    }

    @inlinable
    public mutating func prepend(_ newElement: Element) {
        _makeRoom(for: 1)
        _storage.value.prepend(newElement)
    }

    @inlinable
    public mutating func prepend(contentsOf newElements: some Swift.Collection<Element>) {
        insert(contentsOf: newElements, at: 0)
    }

    @inlinable
    public mutating func prepend(contentsOf newElements: some Swift.Sequence<Element>) {
        _makeRoom(for: newElements.underestimatedCount)
        _storage.value.prepend(copying: newElements)
    }
}
