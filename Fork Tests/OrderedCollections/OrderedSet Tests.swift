import OrderedCollections
import Testing

@Suite
struct `OrderedSet Tests` {
    @Test
    func `a copy keeps its members when the original changes`() {
        var set = OrderedSet(0..<40)
        let copy = set
        set.append(40)
        set.remove(at: 0)
        set.swapAt(0, 1)
        set.reserveCapacity(200)
        #expect(copy.elements == Array(0..<40))
        #expect(set.elements == [2, 1] + Array(3...40))
    }

    @Test
    func `removeAll(where:) that throws keeps the members findable`() {
        struct Stop: Swift.Error {}
        var set = OrderedSet(0..<40)
        #expect(throws: Stop.self) {
            try set.removeAll { element in
                if element == 30 { throw Stop() }
                return element.isMultiple(of: 2)
            }
        }
        #expect(set.allSatisfy { set.firstIndex(of: $0) != nil })
        #expect(set.firstIndex(of: 30) != nil)
    }

    @Test
    func `the contiguous storage holds the members in their order`() {
        let set: OrderedSet = [3, 1, 2]
        #expect(set.withContiguousStorageIfAvailable { Array($0) } == [3, 1, 2])
        #expect(set[1...].withContiguousStorageIfAvailable { Array($0) } == [1, 2])
    }
}
