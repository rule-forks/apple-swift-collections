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

extension RigidDeque: Hashable where Element: Hashable & ~Copyable {
}

extension RigidDeque where Element: Hashable & ~Copyable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.count)
        var offset = 0
        while offset < count {
            nextSpan(after: &offset)._hashContents(into: &hasher)
        }
    }
}
