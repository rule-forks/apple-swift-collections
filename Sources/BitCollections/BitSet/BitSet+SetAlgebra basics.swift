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

public import Bitset

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension BitSet {
    @inlinable
    internal func _contains(_ member: UInt) -> Bool {
        _base.contains(Self._ordinal(member))
    }

    @inlinable
    public func contains(_ member: Int) -> Bool {
        guard let member = UInt(exactly: member) else { return false }
        return _contains(member)
    }
}

extension BitSet {
    @discardableResult
    @usableFromInline
    internal mutating func _insert(_ newMember: UInt) -> Bool {
        do {
            return try _base.insert(Self._ordinal(newMember))
        } catch {
            preconditionFailure("Value out of range")
        }
    }

    @discardableResult
    public mutating func insert(
        _ newMember: Int
    ) -> (inserted: Bool, memberAfterInsert: Int) {
        guard let i = UInt(exactly: newMember) else {
            preconditionFailure("Value out of range")
        }
        return (_insert(i), newMember)
    }

    @discardableResult
    public mutating func update(with newMember: Int) -> Int? {
        insert(newMember).inserted ? nil : newMember
    }
}

extension BitSet {
    @discardableResult
    @usableFromInline
    internal mutating func _remove(_ member: UInt) -> Bool {
        guard _contains(member) else { return false }
        do {
            try _base.remove(Self._ordinal(member))
        } catch {
            preconditionFailure("Value out of range")
        }
        _base.compact()
        return true
    }

    @discardableResult
    public mutating func remove(_ member: Int) -> Int? {
        guard let m = UInt(exactly: member) else { return nil }
        return _remove(m) ? member : nil
    }
}
