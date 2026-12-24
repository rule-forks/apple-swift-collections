import Hash_Trie

@usableFromInline
@frozen
internal struct _Location {
    @usableFromInline
    internal var _descents: SIMD16<UInt8>

    @usableFromInline
    internal var _offset: Int

    internal init<Key, Value>(_ location: Hash.Trie<Key, Value>.Location) {
        _descents = SIMD16()
        for (level, descent) in location.descents.enumerated() {
            _descents[level] = UInt8(descent)
        }
        _descents[14] = location.isEnd ? 1 : 0
        _descents[15] = UInt8(location.descents.count)
        _offset = location.offset
    }
}

extension _Location: Sendable {}

extension _Location {

    @usableFromInline
    internal var description: String {
        var description = "@"
        for level in 0..<Int(_descents[15]) {
            description += ".\(_descents[level])"
        }
        description += _descents[14] == 1 ? ".end(\(_offset))" : "[\(_offset)]"
        return description
    }
}
