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

extension OrderedSet {
    @inlinable
    public init(minimumCapacity: Int, persistent: Bool = false) {
        self.init()
        self._reserveCapacity(minimumCapacity, persistent: persistent)
    }
}

extension OrderedSet {
    @inlinable
    public mutating func reserveCapacity(_ minimumCapacity: Int) {
        self._reserveCapacity(minimumCapacity, persistent: false)
    }
}

extension OrderedSet {
    @inlinable
    internal mutating func _reserveCapacity(
        _ minimumCapacity: Int,
        persistent: Bool
    ) {
        let minimumCapacity = Swift.max(minimumCapacity, 0)
        defer { _checkInvariants() }

        _elements.reserveCapacity(minimumCapacity)

        let currentScale = _scale
        let newScale = Self._scale(forCapacity: minimumCapacity)

        let reservedScale = persistent ? newScale : _reservedScale

        if currentScale < newScale {
            _resize(scale: newScale, reservedScale: reservedScale)
            return
        }

        let requiredScale = Self._scale(forCapacity: self.count)
        let minScale = Swift.max(Swift.max(newScale, reservedScale), requiredScale)
        if minScale < currentScale {
            _resize(scale: minScale, reservedScale: reservedScale)
            return
        }

        _elements.unshare()
        _reservedScale = reservedScale
    }
}
