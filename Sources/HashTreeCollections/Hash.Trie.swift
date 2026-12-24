public import Hash_Trie
import Index
import Ordinal
import Tagged

extension Hash.Trie {
    @usableFromInline
    internal func _element(_ rank: Int) -> (key: Key, value: Value) {
        self[position: Tagged(Ordinal(UInt(rank)))]
    }

    @usableFromInline
    internal func _rank(of key: Key) -> Int? {
        position(of: key).map { Int(bitPattern: $0) }
    }

    @usableFromInline
    internal func _location(_ rank: Int) -> _Location {
        _Location(location(of: Tagged(Ordinal(UInt(rank)))))
    }

    @usableFromInline
    internal func _rank(_ rank: Int, offsetBy distance: Int) -> Int {
        let end = Int(clamping: count)
        precondition(distance >= -rank && distance <= end - rank, "Index offset out of bounds")
        return rank + distance
    }

    @usableFromInline
    internal func _rank(_ rank: Int, offsetBy distance: Int, limitedBy limit: Int) -> Int? {
        let blocks =
            distance >= 0
            ? limit >= rank && distance > limit - rank
            : limit <= rank && distance < limit - rank
        return blocks ? nil : _rank(rank, offsetBy: distance)
    }
}
