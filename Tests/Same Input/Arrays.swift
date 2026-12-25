import BasicContainers

enum Arrays {
    static func rigid(_ input: Input) -> String {
        var random = input.choices(11)
        var log = Log()
        let capacity = input.length + random.pick([0, 0, 1, 2, 8])
        var array = RigidArray<Int>(capacity: capacity)
        for value in input.values(&random) { array.append(value) }
        var copies: [[Int]] = []
        func all(_ array: borrowing RigidArray<Int>) -> [Int] {
            var found: [Int] = []
            for index in 0..<array.count { found.append(array[index]) }
            return found
        }
        func state(_ array: borrowing RigidArray<Int>) -> String {
            "\(all(array)) \(array.count) \(array.capacity) \(array.freeCapacity) \(array.isFull) \(array.isEmpty)"
        }
        log.add("start", state(array))
        for _ in 0..<input.steps(&random) {
            let count = array.count
            let free = array.freeCapacity
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            switch random.number(0...17) {
            case 0: if free > 0 { array.append(input.value(&random)) }
            case 1: log.add("pushLast", array.pushLast(input.value(&random)) as Any)
            case 2: log.add("popLast", array.popLast() as Any)
            case 3: if count > 0 { log.add("removeLast", array.removeLast()) }
            case 4: array.removeLast(random.number(0...count))
            case 5: if free > 0 { _ = array.insert(input.value(&random), at: place) }
            case 6: if place < count { log.add("remove", array.remove(at: place)) }
            case 7: _ = array.removeSubrange(range)
            case 8: _ = array.append(copying: Array(input.few(&random).prefix(free)))
            case 9: _ = array.replaceSubrange(range, copying: Array(input.few(&random).prefix(free + range.count)))
            case 10:
                if count > 0 {
                    let first = random.number(0...(count - 1))
                    array.swapAt(first, random.number(0...(count - 1)))
                    array[first] &+= 1
                }
            case 11:
                var clone = array.clone()
                if clone.count > 0 {
                    clone[0] &+= 100
                    _ = clone.popLast()
                }
                copies.append(all(clone))
            case 12: array.reallocate(capacity: count + random.number(0...4))
            case 13: array.reserveCapacity(random.number(0...(capacity * 2 + 4)))
            case 14: if random.chance(30) { array.removeAll() }
            case 15: array.setCapacity(random.number(count...(count + 9)))
            default:
                let distance = random.number(-place...(count - place))
                log.add("index", array.index(place, offsetBy: distance), array.distance(from: place, to: other), array.startIndex, array.endIndex, array.indices)
                if place < count { log.add(array.index(after: place), array[place]) }
                if place > 0 { log.add(array.index(before: place)) }
            }
            log.add(state(array))
        }
        for copy in copies { log.add("copy", copy) }
        let clone = array.clone()
        let equal = clone == array
        let same = hashed(all(clone)) == hashed(all(array))
        log.add(array.description, array.debugDescription, equal, same)
        return log.text
    }

    static func unique(_ input: Input) -> String {
        var random = input.choices(12)
        var log = Log()
        var array: UniqueArray<Int>
        switch random.number(0...2) {
        case 0: array = UniqueArray<Int>()
        case 1: array = UniqueArray<Int>(minimumCapacity: random.number(0...input.length))
        default: array = UniqueArray<Int>(capacity: input.length)
        }
        for value in input.values(&random) { array.append(value) }
        var copies: [[Int]] = []
        func all(_ array: borrowing UniqueArray<Int>) -> [Int] {
            var found: [Int] = []
            for index in 0..<array.count { found.append(array[index]) }
            return found
        }
        func state(_ array: borrowing UniqueArray<Int>) -> String {
            "\(all(array)) \(array.count) capacity \(array.capacity) \(array.freeCapacity) \(array.isEmpty)"
        }
        log.add("start", state(array))
        for _ in 0..<input.steps(&random) {
            let count = array.count
            let place = random.number(0...count)
            let other = random.number(0...count)
            let range = min(place, other)..<max(place, other)
            switch random.number(0...15) {
            case 0: array.append(input.value(&random))
            case 1: log.add("popLast", array.popLast() as Any)
            case 2: if count > 0 { log.add("removeLast", array.removeLast()) }
            case 3: array.removeLast(random.number(0...count))
            case 4: _ = array.insert(input.value(&random), at: place)
            case 5: if place < count { log.add("remove", array.remove(at: place)) }
            case 6: _ = array.removeSubrange(range)
            case 7: _ = array.append(copying: input.few(&random))
            case 8: _ = array.replaceSubrange(range, copying: input.few(&random))
            case 9:
                if count > 0 {
                    let first = random.number(0...(count - 1))
                    array.swapAt(first, random.number(0...(count - 1)))
                    array[first] &+= 1
                }
            case 10:
                var clone = array.clone()
                clone.append(100)
                clone[0] &+= 100
                copies.append(all(clone))
            case 11: array.reallocate(capacity: count + random.number(0...4))
            case 12: array.reserveCapacity(random.number(0...(count * 2 + 4)))
            case 13: if random.chance(30) { array.removeAll(keepingCapacity: random.chance(50)) }
            default:
                let distance = random.number(-place...(count - place))
                log.add("index", array.index(place, offsetBy: distance), array.distance(from: place, to: other), array.startIndex, array.endIndex, array.indices)
            }
            log.add(state(array))
        }
        for copy in copies { log.add("copy", copy) }
        let clone = array.clone()
        let equal = clone == array
        log.add(array.description, array.debugDescription, equal)
        return log.text
    }
}
