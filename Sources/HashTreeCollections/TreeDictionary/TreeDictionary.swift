// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2019 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Dictionary_Persistent
public import Hash_Trie

@frozen
public struct TreeDictionary<Key: Swift::Hashable, Value> {
    @usableFromInline
    internal var _dictionary: __DictionaryPersistent<_Member<Key>, Value>

    @usableFromInline
    internal var _stamp: UInt

    @inlinable
    internal init(_dictionary: __DictionaryPersistent<_Member<Key>, Value>) {
        self._dictionary = _dictionary
        self._stamp = _newStamp()
    }

    @inlinable
    internal init(_trie: Hash.Trie<_Member<Key>, Value>) {
        self.init(_dictionary: .init(trie: _trie))
    }
}

extension TreeDictionary: Sendable where Key: Sendable, Value: Sendable {}

extension TreeDictionary {
    @inlinable
    public subscript(key: Key) -> Value? {
        get {
            _trie[_Member(key)]
        }
        set {
            if let value = newValue {
                _invalidateIndices()
                _trie.insert(key: _Member(key), value: value)
            } else {
                removeValue(forKey: key)
            }
        }
        _modify {
            _invalidateIndices()
            let member = _Member(key)
            let held = _trie.entry(key: member)?.key
            var value = _trie.remove(key: member)
            defer {
                if let value {
                    _trie.insert(key: held ?? member, value: value)
                }
            }
            yield &value
        }
    }

    @inlinable
    public subscript(key: Key, default defaultValue: @autoclosure () -> Value) -> Value {
        get {
            _trie[_Member(key)] ?? defaultValue()
        }
        set {
            _invalidateIndices()
            _trie.insert(key: _Member(key), value: newValue)
        }
        _modify {
            _invalidateIndices()
            let member = _Member(key)
            let held = _trie.entry(key: member)?.key
            var value = _trie.remove(key: member) ?? defaultValue()
            defer {
                _trie.insert(key: held ?? member, value: value)
            }
            yield &value
        }
    }

    @inlinable
    public func index(forKey key: Key) -> Index? {
        _trie.location(key: _Member(key)).map { Index(_stamp: _stamp, location: $0) }
    }

    @inlinable
    @discardableResult
    public mutating func updateValue(_ value: __owned Value, forKey key: Key) -> Value? {
        _invalidateIndices()
        return _trie.insert(key: _Member(key), value: value)
    }

    @inlinable
    public mutating func updateValue<R>(forKey key: Key, with body: (inout Value?) throws -> R) rethrows -> R {
        try body(&self[key])
    }

    @inlinable
    public mutating func updateValue<R>(
        forKey key: Key,
        default defaultValue: @autoclosure () -> Value,
        with body: (inout Value) throws -> R
    ) rethrows -> R {
        _invalidateIndices()
        let member = _Member(key)
        if !_trie.contains(key: member) {
            _trie.insert(key: member, value: defaultValue())
        }
        let result = try _trie.modify(key: member, body)
        guard let result else { preconditionFailure("The key was inserted above") }
        return result
    }

    @inlinable
    @discardableResult
    public mutating func removeValue(forKey key: Key) -> Value? {
        guard let value = _trie.remove(key: _Member(key)) else { return nil }
        _invalidateIndices()
        return value
    }

    @inlinable
    public mutating func remove(at index: Index) -> Element {
        precondition(_isValid(index), "Invalid index")
        precondition(!index._location.isEnd, "Cannot remove item at end index")
        let element = self[index]
        _invalidateIndices()
        _trie.remove(key: _Member(element.key))
        return element
    }
}

extension TreeDictionary {

    @inlinable
    internal var _trie: Hash.Trie<_Member<Key>, Value> {
        get { _dictionary.trie }
        _modify { yield &_dictionary.trie }
    }
}
