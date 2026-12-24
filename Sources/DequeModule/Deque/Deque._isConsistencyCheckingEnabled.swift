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

import InternalCollectionsUtilities
import Ownership

extension Deque {
    public static var _isConsistencyCheckingEnabled: Bool {
        _isCollectionsInternalCheckingEnabled
    }

    @usableFromInline
    package var _capacity: Int {
        _storage.value.capacity
    }

    @usableFromInline
    package var _startSlot: Int {
        _storage.value._storage._startSlot
    }

    @usableFromInline
    package init(
        _capacity capacity: Int,
        startSlot: Int,
        contents: some Swift.Sequence<Element>
    ) {
        var contents = contents.makeIterator()
        let storage = RigidDeque<Element>(_capacity: capacity, startSlot: startSlot) { target in
            while !target.isFull, let element = contents.next() {
                target.append(element)
            }
        }
        precondition(contents.next() == nil, "More elements than the capacity")
        self.init(_storage: UniqueDeque(_storage: storage))
    }
}
