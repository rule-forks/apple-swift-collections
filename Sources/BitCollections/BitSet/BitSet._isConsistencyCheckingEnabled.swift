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

import Bitset

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension BitSet {
    public static var _isConsistencyCheckingEnabled: Bool {
        _isCollectionsInternalCheckingEnabled
    }

    #if COLLECTIONS_INTERNAL_CHECKS
        @inline(never)
        @_effects(releasenone)
        public func _checkInvariants() {
            precondition(
                (_base.max == nil) == (_base.wordCount == 0),
                "Extraneous tail slot"
            )
        }
    #else
        @inline(__always) @inlinable
        public func _checkInvariants() {}
    #endif
}
