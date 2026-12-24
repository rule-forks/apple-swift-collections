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

import Hash_Trie
#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension TreeDictionary {
    public static var _isConsistencyCheckingEnabled: Bool {
        _isCollectionsInternalCheckingEnabled
    }

    @inlinable
    public func _invariantCheck() {}

    public func _dump(iterationOrder: Bool = false) {
        _trie.visit { print($0) }
        if iterationOrder {
            for element in self { print(element) }
        }
    }

    public static var _maxDepth: Int {
        (Int.bitWidth + 4) / 5
    }

    public var _statistics: _HashTreeStatistics {
        _HashTreeStatistics(_trie, itemStride: MemoryLayout<Key>.stride + MemoryLayout<Value>.stride)
    }
}
