import HeapModule
import Testing

@Suite
struct `Heap Tests` {
    @Test
    func `a copy keeps its elements when the original changes`() {
        var heap: Heap = [5, 1, 9, 4]
        let copy = heap
        heap.insert(0)
        _ = heap.popMax()
        heap.replaceMin(with: 7)
        #expect(copy.unordered.sorted() == [1, 4, 5, 9])
        #expect(copy.min == 1)
        #expect(copy.max == 9)
        #expect(heap.unordered.sorted() == [1, 4, 5, 7])
    }

    @Test
    func `removeAll(where:) that throws keeps every element, in heap order`() {
        struct Stop: Swift.Error {}
        var heap = Heap(0..<20)
        #expect(throws: Stop.self) {
            try heap.removeAll { element in
                if element == 15 { throw Stop() }
                return element.isMultiple(of: 2)
            }
        }
        var ascending: [Int] = []
        while let next = heap.popMin() { ascending.append(next) }
        #expect(ascending == Array(0..<20))
    }

    @Test
    func `an empty heap has no least and no greatest element`() {
        var heap = Heap<Int>()
        heap.reserveCapacity(10)
        #expect(heap.min == nil)
        #expect(heap.max == nil)
        #expect(heap.popMin() == nil)
        #expect(heap.popMax() == nil)
        #expect(heap.unordered.isEmpty)
    }
}
