import HashTreeCollections

/// Neither library promises an order of TreeSet and TreeDictionary, so everything they hold is shown sorted, and an
/// index is checked against the order the same value iterates in.
enum Trees {
    static func set(_ input: Input) -> String {
        var random = input.choices(7)
        var log = Log()
        let start = input.values(&random).map { Key($0, input) }
        var set: TreeSet<Key>
        if random.chance(50) {
            set = TreeSet(start)
        } else {
            set = []
            for key in start { set.insert(key) }
        }
        func state(_ set: TreeSet<Key>) -> String { "\(set.sorted()) \(set.count) \(set.isEmpty)" }
        log.add("start", state(set))
        var copies: [TreeSet<Key>] = []
        for _ in 0..<input.steps(&random) {
            let key = Key(input.value(&random), input)
            let few = input.few(&random).map { Key($0, input) }
            let those = TreeSet(random.chance(20) ? input.values(&random).map { Key($0, input) } : few)
            switch random.number(0...15) {
            case 0, 1: log.add("insert", set.insert(key))
            case 2: log.add("update", set.update(with: key) as Any)
            case 3, 4: log.add("remove", set.remove(key) as Any)
            case 5: if let index = set.firstIndex(of: key) { log.add("removeAt", set.remove(at: index)) }
            case 6: if let index = set.firstIndex(of: key) { log.add("updateAt", set.update(key, at: index)) }
            case 7: copies.append(set)
            case 8: set.removeAll { $0.value % 3 == 0 }
            case 9: set.formUnion(random.chance(50) ? those : TreeSet(set.filter { $0.value % 2 == 0 }))
            case 10: set.formIntersection(random.chance(50) ? those : set.filter { $0.value % 2 == 0 })
            case 11: if random.chance(50) { set.formSymmetricDifference(those) } else { set.formSymmetricDifference(few) }
            case 12: if random.chance(50) { set.subtract(those) } else { set.subtract(few) }
            case 13:
                log.add(
                    "sets", state(set.union(those)), state(set.intersection(those)), state(set.symmetricDifference(those)),
                    state(set.subtracting(those)), state(set.union(few)), state(set.intersection(few)), state(set.filter { $0.value % 2 == 0 }))
                log.add(
                    "relations", set.isSubset(of: those), set.isSuperset(of: those), set.isStrictSubset(of: those),
                    set.isStrictSuperset(of: those), set.isDisjoint(with: those), set.isEqualSet(to: those), set.isSubset(of: few),
                    set.isSuperset(of: few), set.isDisjoint(with: few), set.isEqualSet(to: few), set == those)
            case 14:
                let keys = TreeDictionary(uniqueKeysWithValues: those.map { ($0, 0) }).keys
                log.add("keys", state(set.union(keys)), state(set.intersection(keys)), state(set.subtracting(keys)), set.isSubset(of: keys))
                log.add(state(TreeSet(keys)))
            default:
                let order = Array(set)
                let count = order.count
                let place = random.number(0...count)
                let other = random.number(0...count)
                let index = set.index(set.startIndex, offsetBy: place)
                let second = set.index(set.startIndex, offsetBy: other)
                log.add("index", set.distance(from: set.startIndex, to: index), set.distance(from: index, to: second), index < second, index == second)
                let moved = set.index(index, offsetBy: other - place)
                log.add(moved == second, set.index(index, offsetBy: other - place, limitedBy: set.endIndex) as Any? != nil)
                if place < count { log.add(set[index] == order[place], set.distance(from: set.startIndex, to: set.index(after: index))) }
                if let found = set.firstIndex(of: key) { log.add("found", set[found], set.lastIndex(of: key) == found) } else { log.add("absent", set.contains(key)) }
                let slice = set[min(index, second)..<max(index, second)]
                log.add("slice", slice.count, Array(slice) == Array(order[min(place, other)..<max(place, other)]))
            }
            log.add(state(set), set.contains(key))
        }
        for copy in copies { log.add("copy", state(copy), copy == set) }
        let again = TreeSet(set.sorted().reversed())
        log.add(again == set, hashed(again) == hashed(set), unordered(set.description), unordered(set.debugDescription))
        log.add(Mirror(reflecting: set).children.count)
        let numbers = TreeSet(set.map(\.value))
        let encoder = JSONEncoderBox()
        log.add(encoder.sorted(numbers), encoder.back(numbers))
        log.add(read(TreeSet<Int>.self, random.pick(["[1,2,3]", "[]", "[1,2,1]", "{}", "[1,\"a\"]", "3"]), { "\($0.sorted())" }))
        return log.text
    }

    static func dictionary(_ input: Input) -> String {
        var random = input.choices(8)
        var log = Log()
        let start = input.values(&random).map { (Key($0, input), $0 &* 3) }
        var dictionary: TreeDictionary<Key, Int>
        if random.chance(50) {
            dictionary = TreeDictionary(start, uniquingKeysWith: { $0 &* 31 &+ $1 })
        } else {
            dictionary = [:]
            for (key, value) in start { dictionary[key] = value }
        }
        func state(_ dictionary: TreeDictionary<Key, Int>) -> String {
            "\(dictionary.map { "\($0.key)=\($0.value)" }.sorted()) \(dictionary.count) \(dictionary.isEmpty)"
        }
        log.add("start", state(dictionary))
        var copies: [TreeDictionary<Key, Int>] = []
        for _ in 0..<input.steps(&random) {
            let key = Key(input.value(&random), input)
            let value = random.number(0...99)
            let few = input.few(&random).map { (Key($0, input), $0 &+ 1) }
            let those = TreeDictionary(few, uniquingKeysWith: { first, _ in first })
            switch random.number(0...16) {
            case 0, 1: dictionary[key] = value
            case 2: dictionary[key] = nil
            case 3: log.add("update", dictionary.updateValue(value, forKey: key) as Any)
            case 4: dictionary[key, default: 7] &+= 1
            case 5: log.add("remove", dictionary.removeValue(forKey: key) as Any)
            case 6: if let index = dictionary.index(forKey: key) { log.add("removeAt", dictionary.remove(at: index)) }
            case 7:
                dictionary.updateValue(forKey: key) { held in
                    log.add("held", held as Any)
                    held = held.map { $0 % 2 == 0 ? nil : $0 &+ 1 } ?? value
                }
            case 8: log.add("default", dictionary.updateValue(forKey: key, default: value) { $0 &+= 2; return $0 })
            case 9: dictionary.merge(those, uniquingKeysWith: { $0 &* 31 &+ $1 })
            case 10: dictionary.merge(few, uniquingKeysWith: { $0 &* 31 &+ $1 })
            case 11: dictionary = dictionary.merging(those, uniquingKeysWith: { $1 &* 31 &+ $0 })
            case 12: copies.append(dictionary)
            case 13: dictionary.removeAll { $0.value % 3 == 0 }
            case 14:
                log.add(
                    state(dictionary.filter { $0.value % 2 == 0 }), state(dictionary.mapValues { $0 &* 2 }),
                    state(dictionary.compactMapValues { $0 % 3 == 0 ? nil : $0 }))
                let others = TreeSet(few.map(\.0))
                log.add(
                    "keys", dictionary.keys.intersection(others).sorted(), dictionary.keys.subtracting(others).sorted(),
                    dictionary.keys.intersection(those.keys).sorted(), dictionary.keys.subtracting(those.keys).sorted())
            case 15: dictionary = TreeDictionary(keys: TreeSet(dictionary.keys), valueGenerator: { $0.value &+ value })
            default:
                let order = Array(dictionary.keys)
                let values = Array(dictionary.values)
                let count = order.count
                let place = random.number(0...count)
                let other = random.number(0...count)
                let index = dictionary.index(dictionary.startIndex, offsetBy: place)
                let second = dictionary.index(dictionary.startIndex, offsetBy: other)
                log.add("index", dictionary.distance(from: dictionary.startIndex, to: index), dictionary.distance(from: index, to: second), index < second, index == second)
                log.add(dictionary.index(index, offsetBy: other - place) == second)
                if place < count {
                    log.add(dictionary[index].key == order[place], dictionary[index].value == values[place], dictionary.keys[index] == order[place], dictionary.values[index] == values[place])
                    log.add(dictionary.distance(from: dictionary.startIndex, to: dictionary.index(after: index)))
                }
                log.add(dictionary.keys.contains(key), unordered(dictionary.keys.description), unordered(dictionary.values.description))
            }
            log.add(state(dictionary), dictionary[key] as Any, dictionary.index(forKey: key) != nil)
        }
        for copy in copies { log.add("copy", state(copy), copy == dictionary) }
        var again = TreeDictionary<Key, Int>()
        for (key, value) in dictionary.sorted(by: { $0.key < $1.key }) { again[key] = value }
        log.add(again == dictionary, again.keys == dictionary.keys, hashed(again) == hashed(dictionary))
        // Only the length of a description is compared: its items have no promised order, and hold colons.
        log.add(dictionary.description.count, dictionary.debugDescription.count, Mirror(reflecting: dictionary).children.count)
        let numbers = TreeDictionary(uniqueKeysWithValues: dictionary.map { ($0.key.value, $0.value) })
        log.add(coded(numbers))
        log.add(read(TreeDictionary<Int, Int>.self, random.pick(["{\"1\":2,\"3\":4}", "{}", "[1,2]", "{\"a\":1}", "3"]), { "\($0.sorted { $0.key < $1.key })" }))
        return log.text
    }
}

import Foundation

/// The JSON of a set without a promised order: its items sorted.
struct JSONEncoderBox {
    func sorted(_ set: TreeSet<Int>) -> String {
        do { return try unordered(String(decoding: JSONEncoder().encode(set), as: UTF8.self).replacingOccurrences(of: ",", with: ", ")) } catch { return "throws \(type(of: error))" }
    }
    func back(_ set: TreeSet<Int>) -> Bool {
        (try? JSONDecoder().decode(TreeSet<Int>.self, from: JSONEncoder().encode(set))) == set
    }
}
