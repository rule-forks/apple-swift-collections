#if !COLLECTIONS_SINGLE_MODULE
    import InternalCollectionsUtilities
#endif

extension TreeDictionary.Values {

    @frozen
    public struct Iterator: IteratorProtocol {
        public typealias Element = Value

        @usableFromInline
        internal var _base: TreeDictionary.Iterator

        @inlinable
        internal init(_base: TreeDictionary.Iterator) {
            self._base = _base
        }

        @inlinable
        public mutating func next() -> Element? {
            _base.next()?.value
        }
    }
}

extension TreeDictionary.Values.Iterator: Sendable where Key: Sendable, Value: Sendable {}
