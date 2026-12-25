import ContainersPreview
import TrailingElementsModule

struct Header: TrailingElements {
    typealias Element = Int
    var tag: Int
    let trailingCount: Int
}

enum Cells {
    static func trailing(_ input: Input) -> String {
        var random = input.choices(13)
        var log = Log()
        let count = input.length
        let values = input.values(&random)
        var array: TrailingArray<Header>
        if random.chance(50) {
            array = TrailingArray(header: Header(tag: 1, trailingCount: count), repeating: 7)
        } else {
            // Fewer than the count are written; the rest the initializer of both must fill the same way.
            array = TrailingArray(header: Header(tag: 2, trailingCount: count)) { span in
                for value in values { span.append(value) }
            }
        }
        func all(_ array: borrowing TrailingArray<Header>) -> [Int] {
            var found: [Int] = []
            for index in 0..<array.count { found.append(array[index]) }
            return found
        }
        log.add("start", array.header.tag, array.count, array.startIndex, array.endIndex, array.indices, all(array))
        for _ in 0..<input.steps(&random) {
            if count > 0 {
                let place = random.number(0...(count - 1))
                array[place] &+= input.value(&random)
                log.add(place, array[place])
            }
            array.header.tag &+= 1
            let read = array.elements.count
            let written = array.mutableElements.count
            log.add(array.header.tag, read, written)
        }
        log.add(all(array))
        let total = TrailingArray.withTemporaryValue(header: Header(tag: 3, trailingCount: count), repeating: values.first ?? 0) { temporary in
            all(temporary)
        }
        log.add("temporary", total)

        var box = UniqueBox(values)
        for _ in 0..<input.steps(&random) {
            box.value.append(input.value(&random))
            if random.chance(20) { box.value = input.few(&random) }
            log.add(box.value)
        }
        var other = UniqueBox(box.value)
        other.value.append(-1)
        log.add("copy", box.value, other.value)
        log.add(box.consume(), other.consume())
        return log.text
    }
}
