import OrderedCollections

/// A seeded generator for the operations that take one.
struct Seeded: RandomNumberGenerator {
    var random: Random
    mutating func next() -> UInt64 { random.next() }
}

enum Ordered {
    static func set(_ input: Input) -> String {
        var random = input.choices(5)
        var log = Log()
        let start = input.values(&random).map { Key($0, input) }
        var set: OrderedSet<Key>
        switch random.number(0...2) {
        case 0: set = OrderedSet(start)
        case 1:
            set = OrderedSet(minimumCapacity: input.length, persistent: random.chance(50))
            for key in start { set.append(key) }
        default:
            set = []
            set.append(contentsOf: start)
        }
        log.add("start", set.elements, set.count)
        var copies: [OrderedSet<Key>] = []
        for _ in 0..<input.steps(&random) {
            let count = set.count
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            let key = Key(input.value(&random), input)
            let few = input.few(&random).map { Key($0, input) }
            let those = OrderedSet(random.chance(20) ? input.values(&random).map { Key($0, input) } : few)
            switch random.number(0...27) {
            case 0: log.add("append", set.append(key))
            case 1: log.add("insert", set.insert(key, at: place))
            case 2: log.add("appendMany", set.append(contentsOf: few))
            case 3: log.add("remove", set.remove(key) as Any)
            case 4: log.add("updateOrAppend", set.updateOrAppend(key) as Any)
            case 5: log.add("updateOrInsert", set.updateOrInsert(key, at: place))
            case 6: if place < count, set.firstIndex(of: key).map({ $0 == place }) ?? true { log.add("update", set.update(set[place], at: place)) }
            case 7: if place < count, set.firstIndex(of: key).map({ $0 == place }) ?? true { log.add("replace", set.replace(at: place, with: key)) }
            case 8: if place < count { log.add("removeAt", set.remove(at: place)) }
            case 9: set.removeSubrange(range)
            case 10: if count > 0 { log.add("ends", set.removeFirst(), set.count > 0 ? set.removeLast() as Any : "-") }
            case 11:
                set.removeFirst(random.number(0...(count / 2)))
                set.removeLast(random.number(0...set.count) / 2)
            case 12: copies.append(set)
            case 13: set.removeAll(keepingCapacity: random.chance(50))
            case 14: set.removeAll { $0.value % 3 == 0 }
            case 15: if count > 0 { set.swapAt(random.number(0...(count - 1)), random.number(0...(count - 1))) }
            case 16: if random.chance(50) { set.sort() } else { set.reverse() }
            case 17:
                var generator = Seeded(random: input.choices(random.next()))
                set.shuffle(using: &generator)
            case 18: log.add("partition", set.partition { $0.value % 2 == 0 })
            case 19: set.formUnion(those)
            case 20: set.formIntersection(random.chance(50) ? those : set.filter { $0.value % 2 == 0 })
            case 21: set.formSymmetricDifference(those)
            case 22: set.subtract(those)
            case 23:
                log.add(
                    "sets", set.union(those).elements, set.intersection(those).elements, set.symmetricDifference(those).elements,
                    set.subtracting(those).elements)
                log.add(
                    "relations", set.isSubset(of: those), set.isSuperset(of: those), set.isStrictSubset(of: those),
                    set.isStrictSuperset(of: those), set.isDisjoint(with: those), set.isEqualSet(to: those), set.isSubset(of: Array(those)),
                    set.isSuperset(of: few), set.unordered == those.unordered)
            case 24:
                switch random.number(0...2) {
                case 0: set.moveSubrange(range, to: random.number(0...count))
                case 1: set.move(members: those, to: place)
                default: set.move(indices: (0..<count).filter { $0 % 3 == 0 }.reversed(), to: place)
                }
            case 25:
                let difference = those.difference(from: set)
                log.add("difference", difference.map { "\($0)" }, set.applying(difference) == those)
            case 26: set.reserveCapacity(random.number(0...(count * 2 + 4)))
            default:
                let distance = random.number(-place...(count - place))
                log.add(
                    "index", set.index(place, offsetBy: distance), set.index(place, offsetBy: distance, limitedBy: other) as Any,
                    set.distance(from: place, to: other), set.firstIndex(of: key) as Any, set.lastIndex(of: key) as Any, set.contains(key))
                let slice = set[range]
                log.add("slice", Array(slice), slice.startIndex, slice.count, slice.contains(key), slice.firstIndex(of: key) as Any, slice.description, slice.debugDescription)
            }
            log.add(set.elements, set.count, set.contains(key), set.firstIndex(of: key) as Any)
        }
        for copy in copies { log.add("copy", copy.elements, copy == set) }
        let again = OrderedSet(set.elements)
        log.add(set.description, set.debugDescription, again == set, hashed(again) == hashed(set), Mirror(reflecting: set).children.count)
        let numbers = OrderedSet(set.elements.map(\.value))
        log.add(coded(numbers))
        log.add(read(OrderedSet<Int>.self, random.pick(["[1,2,3]", "[]", "[1,2,1]", "{}", "[1,\"a\"]", "3"]), { "\($0.elements)" }))
        return log.text
    }

    static func dictionary(_ input: Input) -> String {
        var random = input.choices(6)
        var log = Log()
        let start = input.values(&random).map { (Key($0, input), $0 &* 3) }
        var dictionary: OrderedDictionary<Key, Int>
        switch random.number(0...2) {
        case 0: dictionary = OrderedDictionary(start, uniquingKeysWith: { $0 &* 31 &+ $1 })
        case 1:
            dictionary = OrderedDictionary(minimumCapacity: input.length, persistent: random.chance(50))
            for (key, value) in start { dictionary[key] = value }
        default:
            dictionary = [:]
            dictionary.merge(start, uniquingKeysWith: { old, _ in old })
        }
        func state(_ dictionary: OrderedDictionary<Key, Int>) -> String {
            "\(dictionary.keys.elements) \(Array(dictionary.values)) \(dictionary.count) \(dictionary.isEmpty)"
        }
        log.add("start", state(dictionary))
        var copies: [OrderedDictionary<Key, Int>] = []
        for _ in 0..<input.steps(&random) {
            let count = dictionary.count
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            let key = Key(input.value(&random), input)
            let value = random.number(0...99)
            let few = input.few(&random).map { (Key($0, input), $0 &+ 1) }
            switch random.number(0...21) {
            case 0: dictionary[key] = value
            case 1: dictionary[key] = nil
            case 2: log.add("update", dictionary.updateValue(value, forKey: key) as Any)
            case 3: log.add("updateAt", dictionary.updateValue(value, forKey: key, insertingAt: place))
            case 4: dictionary[key, default: 7] &+= 1
            case 5: log.add("removeValue", dictionary.removeValue(forKey: key) as Any)
            case 6: if place < count { log.add("removeAt", dictionary.remove(at: place)) }
            case 7: dictionary.removeSubrange(range)
            case 8: if count > 0 { log.add("ends", dictionary.removeFirst(), dictionary.count > 0 ? dictionary.removeLast() as Any : "-") }
            case 9: dictionary.merge(few, uniquingKeysWith: { $0 &* 31 &+ $1 })
            case 10: copies.append(dictionary)
            case 11: dictionary.removeAll(keepingCapacity: random.chance(50))
            case 12: dictionary.removeAll { $0.value % 3 == 0 }
            case 13: if count > 0 { dictionary.swapAt(random.number(0...(count - 1)), random.number(0...(count - 1))) }
            case 14: if random.chance(50) { dictionary.sort() } else { dictionary.reverse() }
            case 15:
                var generator = Seeded(random: input.choices(random.next()))
                dictionary.shuffle(using: &generator)
            case 16: log.add("partition", dictionary.partition { $0.value % 2 == 0 })
            case 17: if place < count { dictionary.values[place] &+= 1 }
            case 18: dictionary.values.sort()
            case 19:
                let filtered = dictionary.filter { $0.value % 2 == 0 }
                let mapped = dictionary.mapValues { "\($0)" }
                let compacted = dictionary.compactMapValues { $0 % 3 == 0 ? nil : $0 }
                log.add(state(filtered), mapped.description, state(compacted))
            case 20:
                switch random.number(0...2) {
                case 0: dictionary.moveSubrange(range, to: random.number(0...count))
                case 1: dictionary.move(keys: OrderedSet(few.map(\.0)), to: place)
                default: dictionary.move(indices: (0..<count).filter { $0 % 3 == 0 }.reversed(), to: place)
                }
            default:
                log.add("index", dictionary.index(forKey: key) as Any, dictionary[key] as Any, dictionary.keys.contains(key))
                if place < count { log.add(dictionary.elements[place]) }
                let slice = dictionary.elements[range]
                log.add(
                    "slice", Array(slice.keys), Array(slice.values), slice.count, slice.index(forKey: key) as Any, slice.description,
                    slice.debugDescription)
                log.add(dictionary.values.description, dictionary.values.elements[range].description)
            }
            log.add(state(dictionary), dictionary[key] as Any)
        }
        for copy in copies { log.add("copy", state(copy), copy == dictionary) }
        var again = OrderedDictionary<Key, Int>()
        for (key, value) in dictionary { again[key] = value }
        log.add(dictionary.description, dictionary.debugDescription, again == dictionary, hashed(again) == hashed(dictionary))
        log.add(Mirror(reflecting: dictionary).children.count)
        let numbers = OrderedDictionary(uniqueKeysWithValues: dictionary.map { ($0.key.value, $0.value) })
        log.add(coded(numbers))
        log.add(read(OrderedDictionary<Int, Int>.self, random.pick(["[1,2,3,4]", "[]", "[1,2,1,3]", "[1]", "{}", "[1,\"a\"]"]), { $0.description }))
        return log.text
    }
}
