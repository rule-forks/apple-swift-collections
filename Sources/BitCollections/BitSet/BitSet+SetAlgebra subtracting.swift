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
    public func subtracting(_ other: BitSet) -> BitSet {
        var result = self
        result.subtract(other)
        return result
    }

    public func subtracting(_ other: BitSet.Counted) -> BitSet {
        subtracting(other._bits)
    }

    public func subtracting(_ other: Range<Int>) -> BitSet {
        var result = self
        result.subtract(other)
        return result
    }

    @inlinable
    public func subtracting(_ other: __owned some Swift.Sequence<Int>) -> BitSet {
        var result = self
        result.subtract(other)
        return result
    }
}
