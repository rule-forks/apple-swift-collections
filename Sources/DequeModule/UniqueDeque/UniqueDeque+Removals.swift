// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import InternalCollectionsUtilities

extension UniqueDeque where Element: ~Copyable {
    @discardableResult
    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func remove(at index: Int) -> Element {
        _storage.remove(at: index)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func removeAll() {
        _storage.removeAll()
    }

    @discardableResult
    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func removeFirst() -> Element {
        _storage.removeFirst()
    }

    @discardableResult
    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func removeLast() -> Element {
        _storage.removeLast()
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func removeFirst(_ k: Int) {
        _storage.removeFirst(k)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func removeLast(_ k: Int) {
        _storage.removeLast(k)
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func removeSubrange(_ bounds: Range<Int>) {
        _storage.removeSubrange(bounds)
    }
}

extension UniqueDeque where Element: ~Copyable {
    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func popFirst() -> Element? {
        _storage.popFirst()
    }

    @_alwaysEmitIntoClient
    @inline(__always)
    public mutating func popLast() -> Element? {
        _storage.popLast()
    }
}
