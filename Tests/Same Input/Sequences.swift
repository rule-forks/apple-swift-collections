import DequeModule

enum Sequences {
    static func deque(_ input: Input) -> String {
        var random = input.choices(1)
        var log = Log()
        var deque: Deque<Int>
        switch random.number(0...4) {
        case 0: deque = Deque(input.values(&random))
        case 1:
            deque = Deque(minimumCapacity: input.length)
            for value in input.values(&random) { deque.append(value) }
        case 2:
            deque = []
            for value in input.values(&random) { deque.prepend(value) }
        case 3: deque = Deque(repeating: 3, count: input.length)
        default:
            deque = Deque()
            deque.append(contentsOf: input.values(&random))
        }
        log.add("start", Array(deque), deque.count)
        var copies: [Deque<Int>] = []
        for _ in 0..<input.steps(&random) {
            let count = deque.count
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            switch random.number(0...22) {
            case 0: deque.append(input.value(&random))
            case 1: deque.prepend(input.value(&random))
            case 2: deque.append(contentsOf: input.few(&random))
            case 3: deque.prepend(contentsOf: input.few(&random))
            case 4: log.add("popFirst", deque.popFirst() as Any)
            case 5: log.add("popLast", deque.popLast() as Any)
            case 6: if count > 0 { log.add("removeFirst", deque.removeFirst()) }
            case 7: if count > 0 { log.add("removeLast", deque.removeLast()) }
            case 8: deque.removeFirst(random.number(0...count))
            case 9: deque.removeLast(random.number(0...count))
            case 10: deque.insert(input.value(&random), at: place)
            case 11: deque.insert(contentsOf: input.few(&random), at: place)
            case 12: if place < count { log.add("remove", deque.remove(at: place)) }
            case 13: deque.removeSubrange(range)
            case 14: deque.replaceSubrange(range, with: input.few(&random))
            case 15:
                if count > 0 {
                    let first = random.number(0...(count - 1))
                    deque.swapAt(first, random.number(0...(count - 1)))
                    deque[first] &+= 1
                }
            case 16: copies.append(deque)
            case 17: deque.removeAll(keepingCapacity: random.chance(50))
            case 18: deque.reserveCapacity(random.number(0...(count * 2 + 4)))
            case 19:
                let value = input.value(&random)
                deque.removeAll { $0 == value }
            case 20: if random.chance(50) { deque.sort() } else { deque.reverse() }
            case 21:
                let slice = deque[range]
                log.add("slice", Array(slice), slice.startIndex, slice.endIndex, slice.count)
                var changed = slice
                changed.append(1)
                log.add("changed slice", Array(changed))
            default:
                let distance = random.number(-count...count)
                log.add(
                    "index", deque.index(place, offsetBy: distance), deque.index(place, offsetBy: distance, limitedBy: other) as Any,
                    deque.distance(from: place, to: other))
                if place < count { log.add(deque.index(after: place), deque[place]) }
                if place > 0 { log.add(deque.index(before: place), deque[place - 1]) }
                log.add(deque.firstIndex(of: input.value(&random)) as Any)
            }
            log.add(Array(deque), deque.count, deque.isEmpty, deque.first as Any, deque.last as Any)
        }
        for copy in copies { log.add("copy", Array(copy), copy == deque) }
        let again = Deque(Array(deque))
        log.add(deque.description, deque.debugDescription, again == deque, again.hashValue == deque.hashValue)
        log.add(coded(deque))
        log.add(read(Deque<Int>.self, random.pick(["[1,2,3]", "[]", "{}", "[1,\"a\"]", "[1,", "3"]), { "\(Array($0))" }))
        var values: [Int] = []
        for value in deque { values.append(value) }
        log.add("iterated", values, Mirror(reflecting: deque).children.count)
        return log.text
    }

    static func rigidDeque(_ input: Input) -> String {
        var random = input.choices(2)
        var log = Log()
        let capacity = input.length + random.pick([0, 0, 1, 2, 8])
        var deque = RigidDeque<Int>(capacity: capacity)
        for value in input.values(&random) { if random.chance(50) { deque.append(value) } else { deque.prepend(value) } }
        var copies: [[Int]] = []
        func all(_ deque: borrowing RigidDeque<Int>) -> [Int] {
            var found: [Int] = []
            for index in 0..<deque.count { found.append(deque[index]) }
            return found
        }
        func state(_ deque: borrowing RigidDeque<Int>) -> String {
            "\(all(deque)) \(deque.count) \(deque.capacity) \(deque.freeCapacity) \(deque.isFull) \(deque.isEmpty)"
        }
        log.add("start", state(deque))
        for _ in 0..<input.steps(&random) {
            let count = deque.count
            let free = deque.freeCapacity
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            switch random.number(0...20) {
            case 0: if free > 0 { deque.append(input.value(&random)) }
            case 1: if free > 0 { deque.prepend(input.value(&random)) }
            case 2: log.add("pushLast", deque.pushLast(input.value(&random)) as Any)
            case 3: log.add("pushFirst", deque.pushFirst(input.value(&random)) as Any)
            case 4: log.add("popFirst", deque.popFirst() as Any)
            case 5: log.add("popLast", deque.popLast() as Any)
            case 6: if count > 0 { log.add("removeFirst", deque.removeFirst()) }
            case 7: if count > 0 { log.add("removeLast", deque.removeLast()) }
            case 8: deque.removeFirst(random.number(0...count))
            case 9: deque.removeLast(random.number(0...count))
            case 10: if free > 0 { _ = deque.insert(input.value(&random), at: place) }
            case 11: if place < count { log.add("remove", deque.remove(at: place)) }
            case 12: _ = deque.removeSubrange(range)
            case 13: _ = deque.append(copying: Array(input.few(&random).prefix(free)))
            case 14: _ = deque.prepend(copying: Array(input.few(&random).prefix(free)))
            case 15:
                if count > 0 {
                    let first = random.number(0...(count - 1))
                    deque.swapAt(first, random.number(0...(count - 1)))
                    deque[first] &+= 1
                }
            case 16:
                var clone = deque.clone()
                if clone.count > 0 {
                    clone[0] &+= 100
                    _ = clone.popLast()
                }
                copies.append(all(clone))
            case 17: deque.reallocate(capacity: count + random.number(0...4))
            case 18: deque.reserveCapacity(random.number(0...(capacity * 2 + 4)))
            case 19: if random.chance(30) { deque.removeAll() }
            default:
                let distance = random.number(-place...(count - place))
                log.add("index", deque.index(place, offsetBy: distance), deque.startIndex, deque.endIndex, deque.indices)
                if place < count { log.add(deque.index(after: place), deque[place]) }
                if place > 0 { log.add(deque.index(before: place)) }
            }
            log.add(state(deque))
        }
        for copy in copies { log.add("copy", copy) }
        let clone = deque.clone()
        let equal = clone == deque
        log.add(deque.description, deque.debugDescription, equal)
        return log.text
    }

    static func uniqueDeque(_ input: Input) -> String {
        var random = input.choices(3)
        var log = Log()
        var deque: UniqueDeque<Int>
        switch random.number(0...2) {
        case 0: deque = UniqueDeque<Int>()
        case 1: deque = UniqueDeque<Int>(minimumCapacity: random.number(0...input.length))
        default: deque = UniqueDeque<Int>(capacity: input.length)
        }
        for value in input.values(&random) { if random.chance(50) { deque.append(value) } else { deque.prepend(value) } }
        var copies: [[Int]] = []
        func all(_ deque: borrowing UniqueDeque<Int>) -> [Int] {
            var found: [Int] = []
            for index in 0..<deque.count { found.append(deque[index]) }
            return found
        }
        func state(_ deque: borrowing UniqueDeque<Int>) -> String {
            "\(all(deque)) \(deque.count) capacity \(deque.capacity) \(deque.freeCapacity) \(deque.isEmpty)"
        }
        log.add("start", state(deque))
        for _ in 0..<input.steps(&random) {
            let count = deque.count
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            switch random.number(0...17) {
            case 0: deque.append(input.value(&random))
            case 1: deque.prepend(input.value(&random))
            case 2: log.add("popFirst", deque.popFirst() as Any)
            case 3: log.add("popLast", deque.popLast() as Any)
            case 4: if count > 0 { log.add("removeFirst", deque.removeFirst()) }
            case 5: if count > 0 { log.add("removeLast", deque.removeLast()) }
            case 6: deque.removeFirst(random.number(0...count))
            case 7: deque.removeLast(random.number(0...count))
            case 8: _ = deque.insert(input.value(&random), at: place)
            case 9: if place < count { log.add("remove", deque.remove(at: place)) }
            case 10: deque.removeSubrange(range)
            case 11: deque.append(copying: input.few(&random))
            case 12: deque.prepend(copying: input.few(&random))
            case 13:
                if count > 0 {
                    let first = random.number(0...(count - 1))
                    deque.swapAt(first, random.number(0...(count - 1)))
                    deque[first] &+= 1
                }
            case 14:
                var clone = deque.clone()
                clone.append(100)
                clone[0] &+= 100
                copies.append(all(clone))
            case 15: deque.reallocate(capacity: count + random.number(0...4))
            case 16: deque.reserveCapacity(random.number(0...(count * 2 + 4)))
            default:
                if random.chance(30) { deque.removeAll() }
                log.add("index", deque.startIndex, deque.endIndex, deque.indices)
            }
            log.add(state(deque))
        }
        for copy in copies { log.add("copy", copy) }
        let clone = deque.clone()
        let equal = clone == deque
        log.add(deque.description, deque.debugDescription, equal)
        return log.text
    }
}
