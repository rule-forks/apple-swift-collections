// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2022 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//
// Changed by rule.codes: what no module uses any more is taken out.

extension UInt {
    @inlinable @inline(__always)
    package var _lastSetBit: UInt? {
        guard self != 0 else { return nil }
        return UInt(truncatingIfNeeded: self.trailingZeroBitCount)
    }
}
