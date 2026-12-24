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

// `OrderedSet` does not directly conform to `SetAlgebra` because its definition
// of equality conflicts with `SetAlgebra` requirements. However, it still
// implements most `SetAlgebra` requirements (except `insert`, which is replaced
// by `append`).
//
// `OrderedSet` also provides an `unordered` view that explicitly conforms to
// `SetAlgebra`. That view implements `Equatable` by ignoring element order,
// so it can satisfy `SetAlgebra` requirements.

extension OrderedSet {
    @inlinable
    public init() {
        _scale = 0
        _reservedScale = 0
        _bias = 0
        _elements = _Members()
    }
}

extension OrderedSet {
    @inlinable
    public func contains(_ element: Element) -> Bool {
        _find(element).index != nil
    }
}

extension OrderedSet {
    @inlinable
    @discardableResult
    public mutating func remove(_ member: Element) -> Element? {
        let (idx, bucket) = _find(member)
        guard let index = idx else { return nil }
        return _removeExistingMember(at: index, in: bucket)
    }
}
