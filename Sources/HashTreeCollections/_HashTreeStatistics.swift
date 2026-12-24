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

public struct _HashTreeStatistics {
    public internal(set) var nodeCount: Int = 0

    public internal(set) var collisionNodeCount: Int = 0

    public internal(set) var itemCount: Int = 0

    public internal(set) var collisionCount: Int = 0

    public internal(set) var _collisionChainCount: Int = 0

    public internal(set) var maxItemDepth: Int = 0

    internal var _sumItemDepth: Int = 0

    public internal(set) var capacityBytes: Int = 0

    public internal(set) var itemBytes: Int = 0

    public internal(set) var childBytes: Int = 0

    public internal(set) var freeBytes: Int = 0

    public internal(set) var grossBytes: Int = 0
}

extension _HashTreeStatistics {
    internal init<Key, Value>(_ trie: Hash.Trie<Key, Value>, itemStride: Int) {
        self.init()
        trie.visit { node in
            nodeCount += 1
            itemCount += node.elements
            if node.isCollision {
                collisionNodeCount += 1
                collisionCount += node.elements
                _collisionChainCount += node.elements * (node.elements - 1) / 2
            }
            maxItemDepth = Swift.max(maxItemDepth, node.depth)
            _sumItemDepth += (node.depth + 1) * node.elements
            let items = node.elements * itemStride
            let children = node.children * MemoryLayout<AnyObject>.stride
            itemBytes += items
            childBytes += children
            capacityBytes += items + children
            grossBytes += 2 * MemoryLayout<Int>.stride + items + children
        }
    }
}

extension _HashTreeStatistics {

    public var averageItemDepth: Double {
        guard nodeCount > 0 else { return 0 }
        return Double(_sumItemDepth) / Double(itemCount)
    }

    public var memoryEfficiency: Double {
        guard grossBytes > 0 else { return 1 }
        return Double(itemBytes) / Double(grossBytes)
    }

    public var averageNodeSize: Double {
        guard nodeCount > 0 else { return 0 }
        return Double(capacityBytes) / Double(nodeCount)
    }

    public var averageLookupChainLength: Double {
        guard itemCount > 0 else { return 1 }
        return Double(itemCount + _collisionChainCount) / Double(itemCount)
    }
}
