extension _UnsafeBitSet {

    @frozen
    @usableFromInline
    @unsafe
    package struct Iterator: IteratorProtocol {
        @usableFromInline
        internal let _bitset: _UnsafeBitSet

        @usableFromInline
        internal var _index: Int

        @usableFromInline
        @safe
        internal var _word: _Word

        @inlinable
        internal init(_ bitset: _UnsafeBitSet) {
            unsafe self._bitset = bitset
            unsafe self._index = 0
            unsafe self._word = bitset.wordCount > 0 ? bitset._words[0] : .empty
        }

        @_effects(releasenone)
        @usableFromInline
        package mutating func next() -> UInt? {
            if let bit = _word.next() {
                return unsafe Index(word: _index, bit: bit).value
            }
            while unsafe (_index + 1) < _bitset.wordCount {
                unsafe _index += 1
                unsafe _word = _bitset._words[_index]
                if let bit = _word.next() {
                    return unsafe Index(word: _index, bit: bit).value
                }
            }
            return nil
        }
    }
}
