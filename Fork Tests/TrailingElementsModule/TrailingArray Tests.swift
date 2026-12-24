import Testing
import TrailingElementsModule

@Suite
struct `TrailingArray Tests` {
    private struct Sized: TrailingElements {
        typealias Element = UInt64
        var trailingCount: Int
        var tag: UInt8
    }

    private struct Narrow: TrailingElements {
        typealias Element = UInt64
        var length: UInt8
        var trailingCount: Int { Int(length) }
    }

    private final class Token {
        let tally: Tally
        init(_ tally: Tally) { self.tally = tally }
        deinit { tally.destroyed += 1 }
    }

    private final class Tally {
        var destroyed = 0
    }

    private struct Tokens: TrailingElements {
        typealias Element = Token
        var trailingCount: Int
    }

    @Test
    func `elements stand one header stride behind a header with tail padding`() {
        var array = TrailingArray(header: Sized(trailingCount: 2, tag: 1), repeating: 9)
        unsafe array.withUnsafeMutablePointers { header, elements in
            let distance = unsafe Int(bitPattern: elements.baseAddress!) - Int(bitPattern: header)
            #expect(distance == MemoryLayout<Sized>.stride)
        }
        #expect(array.elements[1] == 9)
    }

    @Test
    func `the elements given follow the count the header states`() {
        var array = TrailingArray(header: Sized(trailingCount: 3, tag: 0), repeating: 4)
        array.header.trailingCount = 2
        let throughProperty = array.elements.count
        #expect(throughProperty == 2)
        unsafe array.withUnsafeMutablePointerToHeader { header in
            unsafe header.pointee.trailingCount = 1
        }
        let throughPointer = array.elements.count
        #expect(throughPointer == 1)
    }

    @Test
    func `only the elements the header counts are destroyed`() {
        let tally = Tally()
        do {
            var array = TrailingArray(header: Tokens(trailingCount: 2)) { output in
                output.append(Token(tally))
                output.append(Token(tally))
            }
            unsafe array.withUnsafeMutablePointerToElements { elements in
                unsafe (elements.baseAddress! + 1).deinitialize(count: 1)
            }
            array.header.trailingCount = 1
            #expect(tally.destroyed == 1)
        }
        #expect(tally.destroyed == 2)
    }

    @Test
    func `an over-aligned array given up is taken over again`() {
        let array = TrailingArray(header: Narrow(length: 2), repeating: 7)
        let (pointer, storage) = unsafe array.leakStorage()
        #expect(unsafe UnsafeMutableRawPointer(pointer) != storage)
        let again = unsafe TrailingArray<Narrow>(consuming: pointer, storage: storage)
        #expect(again[1] == 7)
    }

    @Test
    func `padding given up keeps its header`() {
        let padded = TrailingPadding(header: Narrow(length: 3), totalSize: 32)
        let pointer = unsafe padded.leakStorage()
        let again = unsafe TrailingPadding(consuming: pointer)
        #expect(again.header.length == 3)
    }
}
