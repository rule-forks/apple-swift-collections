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

public import Set_Persistent

@frozen
public struct TreeSet<Element: Swift::Hashable> {
    @usableFromInline
    internal var _set: __SetPersistent<_Member<Element>>

    @usableFromInline
    internal var _stamp: UInt

    @inlinable
    internal init(_set: __SetPersistent<_Member<Element>>) {
        self._set = _set
        self._stamp = _newStamp()
    }
}

extension TreeSet: Sendable where Element: Sendable {}
