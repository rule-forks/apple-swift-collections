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

// Changed by rule-forks from the original. The changes are in the history of this repository.

import Ownership

#if !$Embedded
    extension Heap: CustomStringConvertible {
        public var description: String {
            "<\(count) item\(count == 1 ? "" : "s") @\(String(UInt(bitPattern: _base.identity), radix: 16))>"
        }
    }

    extension Heap: CustomDebugStringConvertible {
        public var debugDescription: String {
            description
        }
    }
#endif
