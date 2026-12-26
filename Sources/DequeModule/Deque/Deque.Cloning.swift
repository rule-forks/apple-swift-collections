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

public import Ownership

extension Deque {
    @usableFromInline
    internal enum Cloning: Ownership.Clone {
        @inlinable
        internal static func drain(_: inout UniqueDeque<Element>) {}

        @inlinable
        internal static func clone(_ value: borrowing UniqueDeque<Element>) -> UniqueDeque<Element> {
            value._copy()
        }
    }
}
