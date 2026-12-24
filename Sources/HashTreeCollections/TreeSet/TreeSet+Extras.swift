// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2019 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Hash_Trie
public import Set_Persistent

extension TreeSet {
    @discardableResult
    public mutating func remove(at position: Index) -> Element {
        precondition(_isValid(position))
        let member = self[position]
        _invalidateIndices()
        _set.remove(_Member(member))
        return member
    }

    public mutating func update(_ member: Element, at index: Index) -> Element {
        precondition(_isValid(index), "Invalid index")
        let held = self[index]
        precondition(member == held, "The replacement item must compare equal to the original")
        _invalidateIndices()
        _set.trie.exchange(key: _Member(member))
        return held
    }
}

extension TreeSet {
    @inlinable
    public func filter(_ isIncluded: (Element) throws -> Bool) rethrows -> Self {
        let kept = try _set.trie.filter { try isIncluded($0.key.base) }
        guard Int(clamping: kept.count) != count else { return self }
        return TreeSet(_set: .init(trie: kept))
    }

    @inlinable
    public mutating func removeAll(where shouldBeRemoved: (Element) throws -> Bool) rethrows {
        self = try filter { try !shouldBeRemoved($0) }
    }
}
