// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

extension TrailingArray where Header: ~Copyable, Header.Element: BitwiseCopyable {
    @inlinable
    @unsafe
    public init(header: consuming Header, uninitializedTrailingElements: ()) {
        self.init(_headerOnly: header)
    }
}

extension TrailingArray where Header: Copyable {
    @inlinable
    public static func withTemporaryValue<R: ~Copyable, E>(
        header: consuming Header,
        repeating element: Element,
        body: (inout TrailingArray<Header>) throws(E) -> R
    ) throws(E) -> R {
        return unsafe try _withTemporaryValue(
            header: header,
            uninitializedTrailingElements: ()
        ) { value throws(E) in
            unsafe value._rawElements.initialize(repeating: element)
            return try body(&value)
        }
    }

    @inlinable
    public static func withTemporaryValue<R: ~Copyable, E>(
        header: consuming Header,
        initializingTrailingElementsWith initializer: (inout OutputSpan<Element>) throws(E) -> Void,
        body: (inout TrailingArray<Header>) throws(E) -> R
    ) throws(E) -> R {
        return unsafe try _withTemporaryValue(
            header: header,
            uninitializedTrailingElements: (),
            initializingTrailingElements: { pointer throws(E) in
                try unsafe _initializeTrailingElements(
                    after: pointer,
                    initializer: initializer
                )
            },
            body: body
        )
    }
}

extension TrailingArray {
    @inlinable
    @unsafe
    internal static func _endTemporary(_ array: consuming TrailingArray<Header>) {
        let array = array
        unsafe array._rawElements.deinitialize()
        unsafe array._headerAddress.deinitialize(count: 1)
        _ = unsafe array.leakStorage()
    }

    @inlinable
    @unsafe
    static func _withTemporaryValue<R: ~Copyable, E>(
        header: Header,
        uninitializedTrailingElements: (),
        initializingTrailingElements: (
            UnsafeMutablePointer<Header>
        ) throws(E) -> Void = { _ in },
        body: (inout TrailingArray<Header>) throws(E) -> R
    ) throws(E) -> R {
        let (numBytes, alignment) = _allocationSize(header: header)

        return try withUnsafeTemporaryAllocation(
            byteCount: numBytes,
            alignment: alignment
        ) { buffer throws(E) in
            guard let storagePointer = buffer.baseAddress else {
                preconditionFailure("a temporary allocation has an address")
            }
            let headerPointer = unsafe TrailingArray._headerPointer(fromStorage: storagePointer)
            unsafe headerPointer.initialize(to: header)

            do throws(E) {
                unsafe try initializingTrailingElements(headerPointer)
            } catch {
                unsafe headerPointer.deinitialize(count: 1)
                throw error
            }

            var array = unsafe TrailingArray(
                consuming: headerPointer,
                storage: storagePointer
            )
            do throws(E) {
                let result = try body(&array)
                unsafe _endTemporary(array)
                return result
            } catch {
                unsafe _endTemporary(array)
                throw error
            }
        }
    }
}

extension TrailingArray where Header.Element: BitwiseCopyable {
    @inlinable
    @unsafe
    public static func withTemporaryValue<R: ~Copyable, E>(
        header: consuming Header,
        uninitializedTrailingElements: (),
        body: (inout TrailingArray<Header>) throws(E) -> R
    ) throws(E) -> R {
        return unsafe try _withTemporaryValue(
            header: header,
            uninitializedTrailingElements: ()
        ) { value throws(E) in
            try body(&value)
        }
    }
}
