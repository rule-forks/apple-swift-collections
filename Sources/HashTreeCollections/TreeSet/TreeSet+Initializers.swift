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

public import Empty
public import Hash_Trie
public import Set_Persistent
#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension TreeSet {
    @inlinable
    public init() {
        self.init(_set: .init())
    }

    @inlinable
    public init(_ items: __owned some Swift.Sequence<Element>) {
        if let items = _specialize(items, for: Self.self) {
            self = items
            return
        }
        var set = __SetPersistent<_Member<Element>>()
        for item in items {
            set.insert(_Member(item))
        }
        self.init(_set: set)
    }

    @inlinable
    public init(_ items: __owned TreeSet) {
        self = items
    }

    @inlinable
    public init<Value>(_ items: __owned TreeDictionary<Element, Value>.Keys) {
        self.init(_set: .init(trie: items._base._trie.compactMap(values: { _, _ in Empty<_Member<Element>>() })))
    }
}
