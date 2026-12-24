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

public import InternalCollectionsUtilities

extension RigidDeque where Element: ~Copyable {
    public func isTriviallyIdentical(to other: borrowing Self) -> Bool {
        self._handle.isIdentical(to: other._handle)
    }
}

extension RigidDeque: Equatable where Element: Equatable & ~Copyable {}

extension RigidDeque where Element: Equatable & ~Copyable {
    @inlinable
    public static func == (
        left: borrowing Self,
        right: borrowing Self
    ) -> Bool {
        guard left.count == right.count else { return false }
        guard !left.isTriviallyIdentical(to: right) else { return true }

        return left._elementsEqual(right)
    }
}
