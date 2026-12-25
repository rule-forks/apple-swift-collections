import BasicContainers
import BitCollections
import DequeModule
import HashTreeCollections
import HeapModule
import OrderedCollections
import TrailingElementsModule

/// One call that breaks a precondition, in a few inputs: whether it stops the program. An end of the process on both
/// sides is the same answer; a text on either side is what that library did in its place.
enum Preconditions {
    static func broken(_ input: Input) -> String {
        var random = input.choices(14)
        guard random.chance(10) else { return "-" }
        let count = min(input.length, 70)
        let values = Array(0..<count)
        let past = count + random.pick([0, 1, 64])
        let call = random.number(0...33)
        var found = "call \(call) returned "
        switch call {
        case 0:
            var array = RigidArray<Int>(capacity: count)
            for value in values { array.append(value) }
            array.append(0)
            found += "\(array.count)"
        case 1:
            var array = RigidArray<Int>(capacity: count)
            for value in values { array.append(value) }
            found += "\(array[past])"
        case 2:
            var array = RigidArray<Int>(capacity: count)
            array.removeLast(past + 1)
            found += "\(array.count)"
        case 3:
            var deque = RigidDeque<Int>(capacity: count)
            for value in values { deque.append(value) }
            deque.prepend(0)
            found += "\(deque.count)"
        case 4:
            var deque = RigidDeque<Int>(capacity: count)
            for value in values { deque.append(value) }
            found += "\(deque.remove(at: past))"
        case 5:
            var deque = Deque(values)
            deque.removeFirst(count + 1)
            found += "\(deque.count)"
        case 6: found += "\(Deque(values)[past])"
        case 7:
            var deque = Deque(values)
            deque.insert(0, at: past + 1)
            found += "\(Array(deque))"
        case 8:
            var deque = Deque<Int>()
            found += "\(deque.removeLast())"
        case 9:
            var heap = Heap<Int>()
            found += "\(heap.removeMin())"
        case 10:
            var heap = Heap<Int>()
            found += "\(heap.replaceMax(with: 1))"
        case 11: found += "\(OrderedSet(values)[past])"
        case 12:
            var set = OrderedSet(values)
            found += "\(set.remove(at: past))"
        case 13:
            var set = OrderedSet(values)
            found += "\(set.insert(-1, at: past + 1))"
        case 14:
            var set = OrderedSet(values)
            set.swapAt(0, past)
            found += "\(set.elements)"
        case 15: found += "\(OrderedDictionary(uniqueKeysWithValues: [(1, 1), (1, 2)]).count)"
        case 16: found += "\(TreeDictionary(uniqueKeysWithValues: [(1, 1), (1, 2)]).count)"
        case 17:
            let set = TreeSet(values)
            found += "\(set.distance(from: set.startIndex, to: set.index(after: set.endIndex)))"
        case 18:
            let set = TreeSet(values)
            found += "\(set[set.endIndex])"
        case 19: found += "\(BitArray(repeating: true, count: count)[past])"
        case 20:
            var bits = BitArray(repeating: true, count: count)
            found += "\(bits.remove(at: past))"
        case 21:
            var bits = BitArray(repeating: true, count: count)
            bits.fill(in: 0..<(past + 1), with: false)
            found += "\(bits.count)"
        case 22: found += "\(BitSet(-1..<count).count)"
        case 23:
            var set = BitSet(values)
            found += "\(set.insert(-1))"
        case 24: found += "\(BitSet([-1]).count)"
        case 25:
            var array = UniqueArray<Int>()
            for value in values { array.append(value) }
            _ = array.insert(0, at: past + 1)
            found += "\(array.count)"
        case 26:
            let array = TrailingArray(header: Header(tag: 0, trailingCount: count), repeating: 1)
            found += "\(array[past])"
        case 27:
            let set = OrderedSet(values)
            found += "\(Array(set[0..<(past + 1)]))"
        case 28:
            var dictionary = OrderedDictionary(uniqueKeysWithValues: values.map { ($0, $0) })
            found += "\(dictionary.remove(at: past))"
        case 29:
            var bits = BitArray(repeating: true, count: count)
            bits.resizingShiftRight(by: count + 1)
            found += "\(bits.count)"
        case 30:
            var bits = BitArray(repeating: true, count: count)
            bits.maskingShiftLeft(by: -1)
            found += "\(bits.count)"
        case 31:
            var deque = UniqueDeque<Int>()
            found += "\(deque.removeFirst())"
        case 32:
            let set = BitSet(values)
            found += "\(set[set.endIndex])"
        default:
            var array = UniqueArray<Int>()
            found += "\(array.removeLast())"
        }
        return found
    }
}
