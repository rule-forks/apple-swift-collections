import Buffer
public import Buffer_Linear
public import Cardinal
public import Hash_Table_Indexed
public import Index
public import Memory
public import Ordinal
public import Set
public import Set_Ordered
public import Storage
public import Tagged

@frozen
@usableFromInline
internal struct _Members<Element: Swift::Hashable> {
    @usableFromInline
    internal typealias _Base = Set::Set<Element>.Ordered

    @usableFromInline
    internal final class _Storage {
        @usableFromInline
        internal var members: _Base

        @inlinable
        internal init(_ members: consuming _Base) {
            self.members = members
        }
    }

    @usableFromInline
    internal var _storage: _Storage

    @inlinable
    internal init(minimumCapacity: Int = 0) {
        self._storage = _Storage(
            _Base(minimumCapacity: Self._size(Swift.max(minimumCapacity, 0)))
        )
    }

    @inlinable
    internal init(_ elements: some Swift.Sequence<Element>) {
        self.init(minimumCapacity: elements.underestimatedCount)
        for element in elements {
            _ = _storage.members.insert(element)
        }
    }

    @inlinable
    internal static func _building<C: Swift.Collection<Element>>(
        untilFirstDuplicateIn elements: C
    ) -> (members: Self, end: C.Index) {
        let members = Self(minimumCapacity: elements.underestimatedCount)
        var index = elements.startIndex
        while index != elements.endIndex {
            guard members._storage.members.insert(elements[index]) == nil else { break }
            elements.formIndex(after: &index)
        }
        return (members, index)
    }

    @inlinable
    internal static func _position(_ offset: Int) -> Index::Index<Element> {
        Index::Index<Element>(_unchecked: Ordinal(UInt(bitPattern: offset)))
    }

    @inlinable
    internal static func _size(_ count: Int) -> Index::Index<Element>.Count {
        Index::Index<Element>.Count(UInt(count))
    }

    @inlinable
    internal var identity: ObjectIdentifier { ObjectIdentifier(_storage) }

    @inlinable
    internal var capacity: Int { Int(clamping: _storage.members.capacity) }

    @inlinable
    internal func position(of element: Element) -> Int? {
        _storage.members.index(of: element).map { Int(bitPattern: $0) }
    }
}

// SAFETY: the storage is copy-on-write: every write goes through `unshare()` first, so a storage that
// two threads share is only read, and what it holds is `Sendable`.
extension _Members: @unchecked Sendable where Element: Sendable {}

extension _Members: Swift::RandomAccessCollection {
    @usableFromInline
    internal typealias Index = Int

    @inlinable
    internal var startIndex: Int { 0 }

    @inlinable
    internal var endIndex: Int { Int(clamping: _storage.members.count) }

    @inlinable
    internal subscript(position: Int) -> Element {
        get {
            precondition(position >= 0 && position < endIndex, "Index out of range")
            return _storage.members[Self._position(position)]
        }
        set {
            precondition(position >= 0 && position < endIndex, "Index out of range")
            unshare()
            _ = _storage.members.replace(at: Self._position(position), with: newValue)
        }
    }

    @inlinable
    internal func withUnsafeBufferPointer<R, Failure: Swift.Error>(
        _ body: (UnsafeBufferPointer<Element>) throws(Failure) -> R
    ) throws(Failure) -> R {
        try _storage.members.withSpan { (span: Span<Element>) throws(Failure) -> R in
            try span.withUnsafeBufferPointer(body)
        }
    }

    @inlinable
    internal func withContiguousStorageIfAvailable<R>(
        _ body: (UnsafeBufferPointer<Element>) throws -> R
    ) rethrows -> R? {
        try unsafe withUnsafeBufferPointer(body)
    }
}

extension _Members {
    @inlinable
    internal mutating func unshare() {
        if !isKnownUniquelyReferenced(&_storage) {
            _storage = _Storage(_storage.members.clone())
        }
    }

    @inlinable
    internal mutating func reserveCapacity(_ minimumCapacity: Int) {
        unshare()
        _storage.members.reserve(minimum: Self._size(Swift.max(minimumCapacity, 0)))
    }

    @inlinable
    internal mutating func append(_ element: Element) {
        unshare()
        _ = _storage.members.insert(element)
    }

    @inlinable
    internal mutating func insert(_ element: Element, at offset: Int) {
        unshare()
        precondition(offset >= 0 && offset <= endIndex, "Index out of range")
        _ = _storage.members.insert(element, at: Self._position(offset))
    }

    @inlinable
    @discardableResult
    internal mutating func remove(at offset: Int) -> Element {
        unshare()
        precondition(offset >= 0 && offset < endIndex, "Index out of range")
        return _storage.members.remove(at: Self._position(offset))
    }

    @inlinable
    @discardableResult
    internal mutating func removeLast() -> Element {
        remove(at: endIndex - 1)
    }

    @inlinable
    internal mutating func removeSubrange(_ bounds: Range<Int>) {
        unshare()
        precondition(bounds.lowerBound >= 0 && bounds.upperBound <= endIndex, "Index out of range")
        _storage.members.remove(in: Self._position(bounds.lowerBound)..<Self._position(bounds.upperBound))
    }

    @inlinable
    internal mutating func removeAll(keepingCapacity keepCapacity: Bool) {
        self = Self(minimumCapacity: keepCapacity ? capacity : 0)
    }

    @inlinable
    internal mutating func swapAt(_ i: Int, _ j: Int) {
        unshare()
        precondition(i >= 0 && i < endIndex && j >= 0 && j < endIndex, "Index out of range")
        _storage.members.swap(at: Self._position(i), with: Self._position(j))
    }

    @inlinable
    internal mutating func reverse() {
        unshare()
        _storage.members.reverse()
    }

    @inlinable
    internal mutating func _rewrite<R>(
        _ body: (inout Swift::ContiguousArray<Element>) throws -> R
    ) rethrows -> R {
        var array = ContiguousArray(self)
        defer {
            var members = Self(minimumCapacity: capacity)
            for element in array {
                members.append(element)
            }
            self = members
        }
        return try body(&array)
    }

    @inlinable
    internal mutating func sort(
        by areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows {
        try _rewrite { try $0.sort(by: areInIncreasingOrder) }
    }

    @inlinable
    internal mutating func shuffle(using generator: inout some RandomNumberGenerator) {
        _rewrite { $0.shuffle(using: &generator) }
    }

    @inlinable
    internal mutating func removeAll(
        where shouldBeRemoved: (Element) throws -> Bool
    ) rethrows {
        try _rewrite { try $0.removeAll(where: shouldBeRemoved) }
    }

    @inlinable
    internal mutating func withUnsafeMutableBufferPointer<R>(
        _ body: (inout UnsafeMutableBufferPointer<Element>) throws -> R
    ) rethrows -> R {
        try _rewrite { try $0.withUnsafeMutableBufferPointer(body) }
    }
}

extension _Members where Element: Swift::Comparable {
    @inlinable
    internal mutating func sort() {
        _rewrite { $0.sort() }
    }
}

extension _Members {
    @inlinable
    internal func _contentsEqual(_ other: Self) -> Bool {
        _storage.members.withSpan { (left: Span<Element>) -> Bool in
            other._storage.members.withSpan { (right: Span<Element>) -> Bool in
                guard left.count == right.count else { return false }
                for index in left.indices where left[index] != right[index] { return false }
                return true
            }
        }
    }
}

extension _Members: Swift::Hashable {
    @inlinable
    internal static func == (left: Self, right: Self) -> Bool {
        left.identity == right.identity || left._contentsEqual(right)
    }

    @inlinable
    internal func hash(into hasher: inout Hasher) {
        hasher.combine(count)
        for element in self {
            hasher.combine(element)
        }
    }
}
