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

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension OrderedSet._UnstableInternals {
    package var capacity: Int { base._capacity }
    package var minimumCapacity: Int { base._minimumCapacity }
    package var scale: Int { base._scale }
    package var reservedScale: Int { base._reservedScale }
    package var bias: Int { base._bias }

    public static var isConsistencyCheckingEnabled: Bool {
        _isCollectionsInternalCheckingEnabled
    }
}

extension OrderedSet._UnstableInternals {
    package var hasHashTable: Bool { base._scale != 0 }

    package var hashTableIdentity: ObjectIdentifier? {
        guard base._scale != 0 else { return nil }
        return base._elements.identity
    }

    package var hashTableContents: [Int?] {
        guard base._scale != 0 else { return [] }
        var contents = base._elements.map { base._elements.position(of: $0) }
        contents += repeatElement(nil, count: (1 &<< base._scale) - contents.count)
        return contents
    }

    package mutating func _regenerateHashTable(bias: Int) {
        base._elements.unshare()
        base._bias = bias
        base._checkInvariants()
    }

    @_alwaysEmitIntoClient
    package mutating func reserveCapacity(
        _ minimumCapacity: Int,
        persistent: Bool
    ) {
        base._reserveCapacity(minimumCapacity, persistent: persistent)
        base._checkInvariants()
    }
}

extension OrderedSet {
    package init(
        _scale scale: Int,
        bias: Int,
        contents: some Swift.Sequence<Element>
    ) {
        let contents = ContiguousArray(contents)
        precondition(scale >= Self._scale(forCapacity: contents.count))
        precondition(scale <= Self._maximumScale)
        precondition(bias >= 0 && Self._biasRange(scale: scale).contains(bias))
        precondition(scale >= Self._minimumScale || bias == 0)
        let (members, end) = _Members._building(untilFirstDuplicateIn: contents)
        precondition(end == contents.endIndex, "Duplicate element at index \(end)")
        self.init(_uniqueElements: members)
        self._scale = scale
        self._bias = bias
        _checkInvariants()
    }
}
