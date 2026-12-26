import HashTreeCollections
import Testing

private struct Colliding: Hashable {
    let id: Int
    let note: String
}

@Suite
struct `Tree Tests` {
    @Test
    func `a value changed through the subscript keeps the key that was held`() {
        var dictionary: TreeDictionary<Colliding, [Int]> = [Colliding(id: 1, note: "held"): [1]]
        dictionary[Colliding(id: 1, note: "asked")]?.append(2)
        dictionary[Colliding(id: 1, note: "asked"), default: []].append(3)
        #expect(dictionary.first?.key.note == "held")
        #expect(dictionary.first?.value == [1, 2, 3])
    }

    @Test
    func `the indices of keys with equal hashes walk them in order`() {
        let set = TreeSet((0..<3).map { Colliding(id: $0, note: "") })
        #expect(set.indices.map { set[$0].id } == [0, 1, 2])
        #expect(set.indices.map(\.description) == ["@[0]", "@[1]", "@[2]"])
    }

    @Test
    func `a set operation that changes nothing keeps the indices`() {
        let set: TreeSet = [1, 2, 3]
        let index = set.startIndex
        #expect(set.union([1])[index] == set[index])
        #expect(set.filter { _ in true }[index] == set[index])
    }

    @Test
    func `the intersection with a sequence holds the members of the set`() {
        let set: TreeSet = [Colliding(id: 1, note: "held"), Colliding(id: 2, note: "held")]
        let common = set.intersection([Colliding(id: 1, note: "asked"), Colliding(id: 3, note: "asked")])
        #expect(common.map(\.note) == ["held"])
        #expect(common.map(\.id) == [1])
    }

    @Test
    func `a throwing update keeps the value it changed`() {
        struct Stopped: Swift.Error {}
        var dictionary: TreeDictionary<Int, Int> = [:]
        #expect(throws: Stopped.self) {
            try dictionary.updateValue(forKey: 1, default: 0) { value in
                value = 5
                throw Stopped()
            }
        }
        #expect(dictionary[1] == 5)
    }
}

extension Colliding {

    static func == (left: Self, right: Self) -> Bool { left.id == right.id }

    func hash(into hasher: inout Hasher) {
        hasher.combine(0)
    }
}
