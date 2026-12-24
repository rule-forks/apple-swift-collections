// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2022 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension OrderedSet {
    public func isEqualSet(to other: Self) -> Bool {
        self.unordered == other.unordered
    }

    public func isEqualSet(to other: UnorderedView) -> Bool {
        self.unordered == other
    }

    public func isEqualSet(to other: some Swift.Sequence<Element>) -> Bool {
        if let other = _specialize(other, for: Self.self) {
            return isEqualSet(to: other)
        }

        if self.isEmpty {
            return other.allSatisfy { _ in false }
        }

        #if !$Embedded
            if other is any _UniqueCollection {
                guard other.underestimatedCount <= self.count else { return false }
                var seen = 0
                for item in other {
                    guard self.contains(item) else { return false }
                    seen &+= 1
                }
                precondition(
                    seen <= self.count,
                    "Invalid Collection '\(type(of: other))' (bad underestimatedCount)"
                )
                return seen == self.count
            }
        #endif

        return unsafe _UnsafeBitSet.withTemporaryBitSet(capacity: count) { seen in
            var c = 0
            for item in other {
                guard let index = _find(item).index else { return false }
                if unsafe seen.insert(index) {
                    c &+= 1
                }
            }
            return c == count
        }
    }
}
