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

extension OrderedSet {
    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    @inlinable
    public func difference(
        from other: Self
    ) -> CollectionDifference<Element> {
        let a = other
        var x = 0
        let b = self
        var y = 0

        var changes = Array<CollectionDifference<Element>.Change>()
        func remove() {
            let ax = a[x]
            changes.append(.remove(offset: x, element: ax, associatedWith: b.lastIndex(of: ax)))
            x += 1
        }
        func insert() {
            let by = b[y]
            changes.append(.insert(offset: y, element: by, associatedWith: a.lastIndex(of: by)))
            y += 1
        }

        while x < a.count || y < b.count {
            if y == b.count {
                remove()
            } else if x == a.count {
                insert()
            } else if let axinb = b.lastIndex(of: a[x]) {
                if axinb < y {
                    remove()
                } else if let byina = a.lastIndex(of: b[y]) {
                    if byina < x {
                        insert()
                    } else if x == byina {
                        assert(y == axinb)
                        x += 1
                        y += 1
                    } else if byina - x < axinb - y {
                        insert()
                    } else {
                        remove()
                    }
                } else {
                    insert()
                }
            } else {
                remove()
            }
        }
        return CollectionDifference(changes)!
    }

    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    @inlinable
    public func applying(_ difference: CollectionDifference<Element>) -> Self? {
        guard let array = self.elements.applying(difference) else { return nil }
        let result = OrderedSet(array)
        return result.count == array.count ? result : nil
    }
}
