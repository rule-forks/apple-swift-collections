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
    @frozen
    public struct _UnstableInternals {
        @usableFromInline
        internal var base: OrderedSet

        @inlinable
        init(_ base: OrderedSet) {
            self.base = base
        }
    }

    @inlinable
    public var __unstable: _UnstableInternals {
        @inline(__always)
        get {
            _UnstableInternals(self)
        }

        @inline(__always)
        _modify {
            var view = _UnstableInternals(self)
            self = OrderedSet()
            defer { self = view.base }
            yield &view
        }
    }
}

extension OrderedSet._UnstableInternals: Sendable
where Element: Sendable {}
