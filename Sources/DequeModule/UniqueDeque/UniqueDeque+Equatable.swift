// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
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
    public func isTriviallyIdentical(to other: borrowing Self) -> Bool {
        self._storage.isTriviallyIdentical(to: other._storage)
    }
}

extension UniqueDeque: Equatable where Element: Equatable & ~Copyable {
}

extension UniqueDeque where Element: Equatable & ~Copyable {
    @inlinable
    public static func == (
        left: borrowing Self,
        right: borrowing Self
    ) -> Bool {
        left._storage == right._storage
    }
}
