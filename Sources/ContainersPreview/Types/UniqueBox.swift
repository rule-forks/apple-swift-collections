// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2024 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//
// Changed by rule.codes: the box holds an Ownership.Unique.

public import Ownership

#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

@available(*, deprecated, renamed: "UniqueBox")
public typealias Box = UniqueBox

@frozen
@safe
public struct UniqueBox<Value: ~Copyable>: ~Copyable {

    @usableFromInline
    internal var _base: Ownership.Unique<Value>

    @_alwaysEmitIntoClient
    @_transparent
    public init(_ initialValue: consuming Value) {
        _base = Ownership.Unique(initialValue)
    }
}

extension UniqueBox: Sendable where Value: Sendable & ~Copyable {}

extension UniqueBox where Value: ~Copyable {
    #if compiler(>=6.4) && UnstableContainersPreview
        @_alwaysEmitIntoClient
        public var value: Value {
            @_transparent
            @_unsafeSelfDependentResult
            borrow {
                unsafe _pointer.pointee
            }

            @_transparent
            @_unsafeSelfDependentResult
            mutate {
                unsafe &_pointer.pointee
            }
        }
    #else
        @_alwaysEmitIntoClient
        public var value: Value {
            @_transparent
            unsafeAddress {
                unsafe UnsafePointer(_pointer)
            }

            @_transparent
            unsafeMutableAddress {
                unsafe _pointer
            }
        }
    #endif

    @available(*, deprecated, renamed: "value")
    @_alwaysEmitIntoClient
    public subscript() -> Value {
        @_transparent
        unsafeAddress {
            unsafe UnsafePointer<Value>(_pointer)
        }

        @_transparent
        unsafeMutableAddress {
            unsafe _pointer
        }
    }
}

extension UniqueBox where Value: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    public consuming func consume() -> Value {
        _base.consume()
    }
}

extension UniqueBox where Value: ~Copyable {
    @available(SwiftStdlib 5.0, *)
    public var span: Span<Value> {
        @_alwaysEmitIntoClient
        @_lifetime(borrow self)
        get {
            let span = unsafe Span(_unsafeStart: _pointer, count: 1)
            return unsafe _overrideLifetime(span, borrowing: self)
        }
    }

    @available(SwiftStdlib 5.0, *)
    public var mutableSpan: MutableSpan<Value> {
        @_alwaysEmitIntoClient
        @_lifetime(&self)
        mutating get {
            let span = unsafe MutableSpan(_unsafeStart: _pointer, count: 1)
            return unsafe _overrideLifetime(span, mutating: &self)
        }
    }
}

extension UniqueBox where Value: Copyable {
    @available(*, deprecated, renamed: "value")
    @_alwaysEmitIntoClient
    @_transparent
    public borrowing func copy() -> Value {
        value
    }

    @_alwaysEmitIntoClient
    @_transparent
    public borrowing func clone() -> Self {
        UniqueBox(value)
    }
}

extension UniqueBox where Value: ~Copyable {
    #if compiler(>=6.4) && UnstableContainersPreview
        @available(SwiftStdlib 6.4, *)
        @_alwaysEmitIntoClient
        @_transparent
        @_lifetime(immortal)
        @_unsafeNonescapableResult
        public consuming func leak() -> MutableRef<Value> {
            let p = unsafe _base.leak()
            return unsafe MutableRef<Value>(&p.pointee)
        }
    #endif

    #if compiler(>=6.4) && UnstableContainersPreview
        @available(SwiftStdlib 6.4, *)
        @_alwaysEmitIntoClient
        @_transparent
        @_lifetime(borrow self)
        public func borrow() -> Ref<Value> {
            unsafe Ref(unsafeAddress: UnsafePointer(_pointer), borrowing: self)
        }
    #endif

    #if compiler(>=6.4) && UnstableContainersPreview
        @available(SwiftStdlib 6.4, *)
        @_alwaysEmitIntoClient
        @_transparent
        @_lifetime(&self)
        public mutating func mutate() -> MutableRef<Value> {
            unsafe MutableRef(unsafeAddress: _pointer, mutating: &self)
        }
    #endif
}

extension UniqueBox where Value: ~Copyable {
    @available(*, deprecated, renamed: "Value")
    public typealias T = Value

    @usableFromInline
    internal var _pointer: UnsafeMutablePointer<Value> {
        @_alwaysEmitIntoClient
        @_transparent
        get {
            unsafe _base.address
        }
    }
}
