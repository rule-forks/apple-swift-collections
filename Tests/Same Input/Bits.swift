import BitCollections

enum Bits {
    /// Lengths at the edges of a word.
    private static func length(_ input: Input, _ random: inout Random) -> Int {
        random.chance(20) ? random.pick([63, 64, 65, 127, 128, 129]) : input.length
    }

    private static func text(_ bits: BitArray) -> String { String(bits.map { $0 ? "1" : "0" }) }

    static func array(_ input: Input) -> String {
        var random = input.choices(9)
        var log = Log()
        func made(_ count: Int, _ random: inout Random) -> [Bool] { (0..<count).map { _ in random.chance(50) } }
        var bits: BitArray
        switch random.number(0...3) {
        case 0: bits = BitArray(made(length(input, &random), &random))
        case 1: bits = BitArray(repeating: random.chance(50), count: length(input, &random))
        case 2: bits = BitArray(bitPattern: random.pick([0, 1, -1, 1234567, Int.min, Int.max]))
        default:
            bits = BitArray(minimumCapacity: input.length)
            for bit in made(length(input, &random), &random) { bits.append(bit) }
        }
        log.add("start", text(bits))
        var copies: [BitArray] = []
        for _ in 0..<input.steps(&random) {
            let count = bits.count
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            let bit = random.chance(50)
            let few = made(random.chance(20) ? random.pick([63, 64, 65, 130]) : random.number(0...9), &random)
            let amount = random.chance(20) ? random.pick([63, 64, 65, count + 1]) : random.number(0...(count + 2))
            switch random.number(0...25) {
            case 0: bits.append(bit)
            case 1: bits.append(repeating: bit, count: random.number(0...70))
            case 2: bits.append(contentsOf: few)
            case 3: bits.append(contentsOf: BitArray(few))
            case 4: bits.append(contentsOf: bits[range])
            case 5: bits.insert(bit, at: place)
            case 6: bits.insert(contentsOf: few, at: place)
            case 7: if place < count { log.add("remove", bits.remove(at: place)) }
            case 8: bits.removeSubrange(range)
            case 9: bits.removeFirst(random.number(0...count))
            case 10: bits.removeLast(random.number(0...count))
            case 11: bits.replaceSubrange(range, with: few)
            case 12: if place < count { bits[place] = bit }
            case 13: bits.fill(with: bit)
            case 14: bits.fill(in: range, with: bit)
            case 15: bits.toggleAll()
            case 16: bits.toggleAll(in: range)
            case 17: bits.truncateOrExtend(toCount: random.number(0...(count + 70)), with: bit)
            case 18: bits.resizingShiftLeft(by: amount)
            case 19: bits.resizingShiftRight(by: min(amount, count))
            case 20: bits.maskingShiftLeft(by: amount)
            case 21: bits.maskingShiftRight(by: amount)
            case 22: copies.append(bits)
            case 23:
                let second = BitArray(made(count, &random))
                log.add("other", second == bits, hashed(second) == hashed(bits))
            case 24: if random.chance(50) { bits.reverse() } else { bits.removeAll(keepingCapacity: bit) }
            default:
                let distance = random.number(-place...(count - place))
                log.add("index", bits.index(place, offsetBy: distance), bits.index(place, offsetBy: distance, limitedBy: other) as Any, bits.distance(from: place, to: other))
                log.add("slice", text(BitArray(bits[range])), bits[range].count, bits.firstIndex(of: bit) as Any, bits.lastIndex(of: bit) as Any)
                log.add(Int(exactly: bits) as Any, UInt8(truncatingIfNeeded: bits))
                if count < 64 { log.add(Int(bits)) }
            }
            log.add(text(bits), bits.count, bits.first as Any, bits.last as Any)
        }
        for copy in copies { log.add("copy", text(copy), copy == bits) }
        let again = BitArray(Array(bits))
        log.add(again == bits, hashed(again) == hashed(bits), bits.description, bits.debugDescription, Mirror(reflecting: bits).children.count)
        log.add(BitArray(bits.description) == bits, BitArray(random.pick(["", "0101", "<0101>", "012", "<>", "<1"])) as Any)
        log.add(coded(bits))
        log.add(read(BitArray.self, random.pick(["[1,0]", "[64,0]", "[3,5]", "[]", "[-1]", "{}", "[65,1]"]), { text($0) }))
        return log.text
    }

    static func set(_ input: Input) -> String {
        var random = input.choices(10)
        var log = Log()
        let limit = random.pick([0, 1, 63, 64, 65, 128, 129, max(4, input.length * 4), 10_000])
        func member(_ random: inout Random) -> Int { random.number(0...limit) }
        func members(_ count: Int, _ random: inout Random) -> [Int] { (0..<count).map { _ in member(&random) } }
        var set: BitSet
        switch random.number(0...3) {
        case 0: set = BitSet(members(input.length, &random))
        case 1: set = BitSet(0..<limit)
        case 2:
            set = BitSet(reservingCapacity: limit)
            for value in members(input.length, &random) { set.insert(value) }
        default: set = BitSet(words: (0..<random.number(0...4)).map { _ in UInt(truncatingIfNeeded: random.pick([0, 1, random.next(), UInt64.max])) })
        }
        func state(_ set: BitSet) -> String { "\(Array(set)) \(set.count) \(set.isEmpty)" }
        log.add("start", state(set))
        var copies: [BitSet] = []
        for _ in 0..<input.steps(&random) {
            let value = member(&random)
            let few = members(random.number(0...5), &random)
            let those = BitSet(random.chance(30) ? members(input.length, &random) : few)
            let low = member(&random)
            let high = member(&random)
            let range = min(low, high)..<max(low, high)
            switch random.number(0...19) {
            case 0, 1: log.add("insert", set.insert(value))
            case 2: log.add("update", set.update(with: value) as Any)
            case 3: log.add("remove", set.remove(value) as Any, set.remove(-value - 1) as Any)
            case 4: if let index = set.firstIndex(of: value) { log.add("removeAt", set.remove(at: index)) }
            case 5: set[member: value] = random.chance(50)
            case 6: copies.append(set)
            case 7: set.formUnion(those)
            case 8: set.formIntersection(those)
            case 9: set.formSymmetricDifference(those)
            case 10: set.subtract(those)
            case 11: set.formUnion(range)
            case 12: set.formIntersection(range)
            case 13: set.formSymmetricDifference(range)
            case 14: set.subtract(range)
            case 15:
                set.formUnion(few)
                set.formSymmetricDifference(few.map { $0 + 1 })
            case 16:
                log.add(
                    "sets", state(set.union(those)), state(set.intersection(those)), state(set.symmetricDifference(those)),
                    state(set.subtracting(those)), state(set.union(range)), state(set.intersection(few)), state(set.subtracting(few + [-1])),
                    state(set.filter { $0 % 2 == 0 }))
                log.add(
                    "relations", set.isSubset(of: those), set.isSuperset(of: those), set.isStrictSubset(of: those),
                    set.isStrictSuperset(of: those), set.isDisjoint(with: those), set.isEqualSet(to: those), set.isSubset(of: range),
                    set.isSuperset(of: range), set.isStrictSubset(of: range), set.isStrictSuperset(of: range), set.isDisjoint(with: range),
                    set.isEqualSet(to: range), set.isSubset(of: few + [-1]), set.isSuperset(of: few), set.isEqualSet(to: few))
            case 17:
                var counted = set.counted
                log.add("counted", counted.count, counted.contains(value), counted.insert(value), counted.remove(value) as Any, counted.count)
                counted.formUnion(those)
                log.add(counted.count, counted.min() as Any, counted.max() as Any, counted.description, counted.debugDescription, counted.uncounted == set.union(those))
                set = counted.uncounted
            case 18:
                var generator = Seeded(random: input.choices(random.next()))
                let chosen = BitSet.random(upTo: limit, using: &generator)
                log.add("random", state(chosen))
            default:
                let count = set.count
                let place = random.number(0...count)
                let other = random.number(0...count)
                let index = set.index(set.startIndex, offsetBy: place)
                let second = set.index(set.startIndex, offsetBy: other)
                log.add("index", set.distance(from: set.startIndex, to: index), set.distance(from: index, to: second), index < second, index == second)
                log.add(set.index(index, offsetBy: other - place) == second, set.index(index, offsetBy: other - place, limitedBy: set.endIndex) as Any? != nil)
                if place < count { log.add(set[index], set.distance(from: set.startIndex, to: set.index(after: index)), index.description, index.debugDescription) }
                if place > 0 { log.add(set[set.index(before: index)]) }
                log.add("slice", Array(set[members: range]), set.min() as Any, set.max() as Any, set.contains(value), set.contains(-1))
                log.add(Array(IteratorSequence(set.makeIterator(from: index))))
            }
            log.add(state(set), set.contains(value))
        }
        for copy in copies { log.add("copy", state(copy), copy == set) }
        let again = BitSet(Array(set))
        log.add(again == set, hashed(again) == hashed(set), set.description, set.debugDescription, Mirror(reflecting: set).children.count)
        log.add(coded(set))
        log.add(read(BitSet.self, random.pick(["[1]", "[]", "[0]", "[5,9]", "{}", "[-1]", "[\"a\"]"]), { state($0) }))
        return log.text
    }
}
