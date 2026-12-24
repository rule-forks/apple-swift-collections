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
    public import InternalCollectionsUtilities
#endif

extension OrderedSet {
    #if compiler(>=6.3)
        @inline(always)
    #else
        @inline(__always)
    #endif
    @inlinable
    public mutating func moveSubrange(
        _ range: some RangeExpression<Index>,
        to destination: Index
    ) {
        let range = range.relative(to: self)
        precondition(
            destination >= 0 && destination <= count,
            "Destination index \(destination) out of range 0 ... \(count)"
        )
        let target =
            destination
            - Swift.max(0, Swift.min(range.count, destination - range.lowerBound))
        _moveSubrange(range, to: target)
    }

    @inlinable
    internal mutating func _moveSubrange(
        _ range: Range<Index>,
        to destination: Index
    ) {
        let c = range.count
        guard c > 0 else { return }
        _failEarlyRangeCheck(range, bounds: startIndex..<endIndex)
        precondition(
            destination >= 0 && destination <= count - c,
            "Destination index \(destination) out of range 0 ... \(count - c)"
        )
        guard range.lowerBound != destination else { return }
        unsafe _elements.withUnsafeMutableBufferPointer { buffer in
            unsafe buffer._moveSubrange(
                range.lowerBound..<range.lowerBound + c,
                toOffset: destination
            )
        }
        _checkInvariants()
    }

    @inlinable
    public mutating func move(
        members elements: some Swift.Sequence<Element>,
        to destination: Index
    ) {
        unsafe _move(members: elements, to: destination)
    }

    @inlinable
    public mutating func move(
        indices: some Swift.Sequence<Index>,
        to destination: Index
    ) {
        unsafe _move(indices: indices, to: destination)
    }
}

extension OrderedSet {
    @inlinable
    internal mutating func _move(
        indices: some Swift.Sequence<Index>,
        to destination: Index,
        applyingTo body: (
            UnsafeBufferPointer<Int>, UnsafeBufferPointer<Int>, Bool, Int
        ) -> Void = { _, _, _, _ in }
    ) {
        precondition(
            destination >= 0 && destination <= count,
            "Destination index \(destination) out of range 0 ... \(count)"
        )
        let handled: Void? = indices.withContiguousStorageIfAvailable { buffer in
            unsafe _move(fromIndices: buffer, to: destination, applyingTo: body)
        }
        if handled != nil { return }

        var isContiguousRange = true
        var isSorted = true
        var below = 0
        var prev = -1
        var sourceOffsets: [Int] = []
        sourceOffsets.reserveCapacity(indices.underestimatedCount)
        for index in indices {
            precondition(
                index >= 0 && index < count,
                "Index \(index) at \(sourceOffsets.count) out of bounds 0 ..< \(count)"
            )
            if prev >= 0 {
                if index <= prev {
                    isSorted = false
                    isContiguousRange = false
                } else if index != prev + 1 {
                    isContiguousRange = false
                }
            }
            if index < destination { below += 1 }
            prev = index
            sourceOffsets.append(index)
        }
        let target = destination - below
        sourceOffsets.withUnsafeBufferPointer { sourceOffsets in
            unsafe _move(
                sourceOffsets: sourceOffsets,
                isContiguousRange: isContiguousRange,
                isSorted: isSorted,
                to: target,
                applyingTo: body
            )
        }
    }

    @inlinable
    internal mutating func _move(
        fromIndices sourceOffsets: UnsafeBufferPointer<Int>,
        to destination: Index,
        applyingTo body: (
            UnsafeBufferPointer<Int>, UnsafeBufferPointer<Int>, Bool, Int
        ) -> Void = { _, _, _, _ in }
    ) {
        precondition(
            destination >= 0 && destination <= count,
            "Destination index \(destination) out of range 0 ... \(count)"
        )
        var isContiguousRange = true
        var isSorted = true
        var below = 0
        for i in 0..<sourceOffsets.count {
            let index = unsafe sourceOffsets[i]
            precondition(
                index >= 0 && index < count,
                "Index \(index) at \(i) out of bounds 0 ..< \(count)"
            )
            if i > 0 {
                let prev = unsafe sourceOffsets[i - 1]
                if index <= prev {
                    isSorted = false
                    isContiguousRange = false
                } else if index != prev + 1 {
                    isContiguousRange = false
                }
            }
            if index < destination { below += 1 }
        }
        let target = destination - below
        unsafe _move(
            sourceOffsets: sourceOffsets,
            isContiguousRange: isContiguousRange,
            isSorted: isSorted,
            to: target,
            applyingTo: body
        )
    }

    @inlinable
    internal mutating func _move(
        members elements: some Swift.Sequence<Element>,
        to destination: Index,
        applyingTo body: (
            UnsafeBufferPointer<Int>, UnsafeBufferPointer<Int>, Bool, Int
        ) -> Void = { _, _, _, _ in }
    ) {
        precondition(
            destination >= 0 && destination <= count,
            "Destination index \(destination) out of range 0 ... \(count)"
        )
        let handled: Void? = elements.withContiguousStorageIfAvailable { source in
            guard source.count > 0 else { return }
            _withUnsafeTemporaryAllocation(
                of: Int.self,
                capacity: source.count
            ) { sourceOffsets in
                var isContiguousRange = true
                var isSorted = true
                var below = 0
                var c = 0
                for i in 0..<source.count {
                    guard let index = unsafe _find(source[i]).index else { continue }
                    if c > 0 {
                        let prev = unsafe sourceOffsets[c - 1]
                        if index <= prev {
                            isSorted = false
                            isContiguousRange = false
                        } else if index != prev + 1 {
                            isContiguousRange = false
                        }
                    }
                    if index < destination { below += 1 }
                    unsafe sourceOffsets[c] = index
                    c += 1
                }
                unsafe _move(
                    sourceOffsets: UnsafeBufferPointer(rebasing: sourceOffsets[..<c]),
                    isContiguousRange: isContiguousRange,
                    isSorted: isSorted,
                    to: destination - below,
                    applyingTo: body
                )
            }
        }
        if handled != nil { return }

        var isContiguousRange = true
        var isSorted = true
        var below = 0
        var prev = -1
        var sourceOffsets: [Int] = []
        sourceOffsets.reserveCapacity(elements.underestimatedCount)
        for element in elements {
            guard let index = _find(element).index else { continue }
            if prev >= 0 {
                if index <= prev {
                    isSorted = false
                    isContiguousRange = false
                } else if index != prev + 1 {
                    isContiguousRange = false
                }
            }
            if index < destination { below += 1 }
            prev = index
            sourceOffsets.append(index)
        }
        let target = destination - below
        sourceOffsets.withUnsafeBufferPointer { sourceOffsets in
            unsafe _move(
                sourceOffsets: sourceOffsets,
                isContiguousRange: isContiguousRange,
                isSorted: isSorted,
                to: target,
                applyingTo: body
            )
        }
    }

    @inlinable
    internal mutating func _move(
        sourceOffsets: UnsafeBufferPointer<Int>,
        isContiguousRange: Bool,
        isSorted: Bool,
        to target: Index,
        applyingTo body: (
            UnsafeBufferPointer<Int>, UnsafeBufferPointer<Int>, Bool, Int
        ) -> Void
    ) {
        let c = sourceOffsets.count
        guard c > 0 else { return }

        if unsafe isContiguousRange && sourceOffsets[0] == target { return }

        if isSorted {
            unsafe _applyMove(
                sourceOffsets: sourceOffsets,
                sortedSources: sourceOffsets,
                isContiguousRange: isContiguousRange,
                to: target,
                applyingTo: body
            )
        } else {
            _withUnsafeTemporaryAllocation(of: Int.self, capacity: c) { sortedBuffer in
                unsafe sortedBuffer.baseAddress!.initialize(
                    from: sourceOffsets.baseAddress!,
                    count: c
                )
                var sorted = unsafe sortedBuffer
                unsafe sorted.sort()
                for i in 1..<c {
                    precondition(
                        unsafe sortedBuffer[i] != sortedBuffer[i - 1],
                        "Duplicate element in move list"
                    )
                }
                unsafe _applyMove(
                    sourceOffsets: sourceOffsets,
                    sortedSources: UnsafeBufferPointer(sortedBuffer),
                    isContiguousRange: isContiguousRange,
                    to: target,
                    applyingTo: body
                )
            }
        }
        _checkInvariants()
    }

    @inlinable
    @unsafe
    internal mutating func _applyMove(
        sourceOffsets: UnsafeBufferPointer<Int>,
        sortedSources: UnsafeBufferPointer<Int>,
        isContiguousRange: Bool,
        to destination: Index,
        applyingTo body: (
            UnsafeBufferPointer<Int>, UnsafeBufferPointer<Int>, Bool, Int
        ) -> Void
    ) {
        unsafe _elements.withUnsafeMutableBufferPointer { buffer in
            unsafe buffer._move(
                sourceOffsets: sourceOffsets,
                sortedSources: sortedSources,
                isContiguousRange: isContiguousRange,
                to: destination
            )
        }
        unsafe body(sourceOffsets, sortedSources, isContiguousRange, destination)
    }
}

extension UnsafeMutableBufferPointer {
    @inlinable
    internal func _move(
        sourceOffsets: UnsafeBufferPointer<Int>,
        sortedSources: UnsafeBufferPointer<Int>,
        isContiguousRange: Bool,
        to destination: Int
    ) {
        let c = sourceOffsets.count
        let minSource = unsafe sortedSources[0]

        if isContiguousRange {
            unsafe _moveSubrange(minSource..<minSource + c, toOffset: destination)
            return
        }

        if unsafe sortedSources[c - 1] - minSource == c - 1 {
            unsafe _moveSubrange(minSource..<minSource + c, toOffset: destination)
            _withUnsafeTemporaryAllocation(of: Int.self, capacity: c) { perm in
                for i in 0..<c {
                    unsafe perm[i] = sourceOffsets[i] - minSource
                }
                unsafe _applyPermutation(perm, offset: destination)
            }
            return
        }

        unsafe _moveScattered(
            movingFrom: sourceOffsets,
            sortedSources: sortedSources,
            to: destination,
            totalCount: count
        )
    }

    @inlinable
    internal func _moveSubrange(
        _ source: Range<Int>,
        toOffset destination: Int
    ) {
        let src = source.lowerBound
        let count = source.count
        if destination < src {
            unsafe _reverse(destination..<src)
            unsafe _reverse(src..<src + count)
            unsafe _reverse(destination..<src + count)
        } else {
            unsafe _reverse(src..<src + count)
            unsafe _reverse(src + count..<destination + count)
            unsafe _reverse(src..<destination + count)
        }
    }

    @inlinable
    internal func _reverse(_ range: Range<Int>) {
        var lo = range.lowerBound
        var hi = range.upperBound - 1
        while lo < hi {
            unsafe swapAt(lo, hi)
            lo += 1
            hi -= 1
        }
    }

    @inlinable
    internal func _moveScattered(
        movingFrom sourceOffsets: UnsafeBufferPointer<Int>,
        sortedSources: UnsafeBufferPointer<Int>,
        to destination: Int,
        totalCount: Int
    ) {
        let count = sourceOffsets.count
        _withUnsafeTemporaryAllocation(
            of: Element.self,
            capacity: count
        ) { saved in
            for i in 0..<count {
                unsafe saved.initializeElement(at: i, to: self[sourceOffsets[i]])
            }
            defer { unsafe saved.baseAddress!.deinitialize(count: count) }

            unsafe _compactAndPlace(
                removing: sortedSources,
                inserting: saved,
                at: destination,
                totalCount: totalCount
            )
        }
    }

    @inlinable
    internal func _compactAndPlace(
        removing sortedRemovals: UnsafeBufferPointer<Int>,
        inserting insertions: UnsafeMutableBufferPointer<Element>,
        at destination: Int,
        totalCount: Int
    ) {
        let removalCount = sortedRemovals.count

        var writeLeft = 0
        var readLeft = 0
        var si = 0
        while writeLeft < destination {
            if unsafe si < removalCount && sortedRemovals[si] == readLeft {
                si += 1
                readLeft += 1
            } else {
                if writeLeft != readLeft {
                    unsafe self[writeLeft] = self[readLeft]
                }
                writeLeft += 1
                readLeft += 1
            }
        }

        var writeRight = totalCount - 1
        var readRight = totalCount - 1
        var sj = removalCount - 1
        while writeRight >= destination + removalCount {
            if unsafe sj >= 0 && sortedRemovals[sj] == readRight {
                sj -= 1
                readRight -= 1
            } else {
                if writeRight != readRight {
                    unsafe self[writeRight] = self[readRight]
                }
                writeRight -= 1
                readRight -= 1
            }
        }

        for i in 0..<removalCount {
            unsafe self[destination + i] = insertions[i]
        }
    }

    @inlinable
    internal func _applyPermutation(
        _ perm: UnsafeMutableBufferPointer<Int>,
        offset: Int
    ) {
        for start in 0..<perm.count {
            guard unsafe perm[start] != start else { continue }
            var j = start
            let temp = unsafe self[offset + j]
            while unsafe perm[j] != start {
                let from = unsafe perm[j]
                unsafe self[offset + j] = self[offset + from]
                unsafe perm[j] = j
                j = from
            }
            unsafe self[offset + j] = temp
            unsafe perm[j] = j
        }
    }
}

extension UnsafeBufferPointer where Element == Int {
    @inlinable
    internal func _sortedCount(below value: Int) -> Int {
        var lo = 0
        var hi = count
        while lo < hi {
            let mid = lo + (hi - lo) / 2
            if unsafe self[mid] < value {
                lo = mid + 1
            } else {
                hi = mid
            }
        }
        return lo
    }
}
