import HeapModule

enum Priorities {
    static func heap(_ input: Input) -> String {
        var random = input.choices(4)
        var log = Log()
        var heap: Heap<Int>
        switch random.number(0...3) {
        case 0: heap = Heap(input.values(&random))
        case 1:
            heap = Heap(minimumCapacity: input.length)
            for value in input.values(&random) { heap.insert(value) }
        case 2:
            heap = []
            heap.insert(contentsOf: input.values(&random))
        default:
            heap = Heap()
            for value in input.values(&random) { heap.insert(value) }
        }
        // `unordered` promises no order, so it is sorted.
        func state(_ heap: Heap<Int>) -> String {
            "\(heap.unordered.sorted()) \(heap.count) \(heap.isEmpty) \(String(describing: heap.min)) \(String(describing: heap.max))"
        }
        log.add("start", state(heap))
        var copies: [Heap<Int>] = []
        for _ in 0..<input.steps(&random) {
            switch random.number(0...12) {
            case 0: heap.insert(input.value(&random))
            case 1: heap.insert(contentsOf: input.few(&random))
            case 2: heap.insert(contentsOf: input.values(&random))
            case 3: log.add("popMin", heap.popMin() as Any)
            case 4: log.add("popMax", heap.popMax() as Any)
            case 5: if !heap.isEmpty { log.add("removeMin", heap.removeMin()) }
            case 6: if !heap.isEmpty { log.add("removeMax", heap.removeMax()) }
            case 7: if !heap.isEmpty { log.add("replaceMin", heap.replaceMin(with: input.value(&random))) }
            case 8: if !heap.isEmpty { log.add("replaceMax", heap.replaceMax(with: input.value(&random))) }
            case 9:
                let value = input.value(&random)
                heap.removeAll { $0 < value && $0 % 3 == 0 }
            case 10: copies.append(heap)
            case 11: heap.reserveCapacity(random.number(0...(heap.count * 2 + 4)))
            default: heap.insert(random.pick([Int.min, Int.max, 0, -1]))
            }
            log.add(state(heap))
        }
        for var copy in copies {
            var order: [Int] = []
            while let value = copy.popMin() { order.append(value) }
            log.add("copy", order)
        }
        // A description names the address of the storage, which differs from run to run.
        log.add(withoutAddress(heap.description), withoutAddress(heap.debugDescription))
        var order: [Int] = []
        while let value = heap.popMax() { order.append(value) }
        log.add("emptied", order)
        return log.text
    }
}

private func withoutAddress(_ text: String) -> String {
    String(text.prefix { $0 != "@" })
}
