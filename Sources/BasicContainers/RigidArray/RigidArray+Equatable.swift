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

extension RigidArray where Element: ~Copyable {
    public func isTriviallyIdentical(to other: borrowing Self) -> Bool {
        self.span.isIdentical(to: other.span) && self.capacity == other.capacity
    }
}

extension RigidArray: Equatable where Element: Equatable & ~Copyable {
}

extension RigidArray where Element: Equatable & ~Copyable {
    @inlinable
    public static func == (
        left: borrowing Self,
        right: borrowing Self
    ) -> Bool {
        left.span._elementsEqual(to: right.span)
    }
}
