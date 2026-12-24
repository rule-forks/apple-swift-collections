@usableFromInline
@frozen
internal struct _Member<Base: Swift::Hashable>: Swift::Hashable {
    @usableFromInline
    internal let base: Base

    @inlinable
    internal init(_ base: Base) {
        self.base = base
    }
}

extension _Member: Sendable where Base: Sendable {}

extension _Member {

    @inlinable
    internal var hashValue: Int {
        base._rawHashValue(seed: 0)
    }

    @inlinable
    internal func hash(into hasher: inout Hasher) {
        hasher.combine(hashValue)
    }

    @inlinable
    internal static func == (left: Self, right: Self) -> Bool {
        left.base == right.base
    }
}
