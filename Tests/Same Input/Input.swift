import Foundation

/// One input: a seed, and how long the values are that each operation starts from.
struct Input: CustomStringConvertible {
    let seed: UInt64
    let length: Int
    let collisions: Int

    init(_ random: inout Random) {
        seed = random.next()
        switch random.number(0...99) {
        case 0..<10: length = 0
        case 10..<20: length = 1
        case 20..<55: length = random.number(2...8)
        case 55..<95: length = random.number(9...70)
        default: length = random.pick([127, 128, 129, 255, 256, 257, 1000, 2000])
        }
        collisions = random.pick([1, 2, 7, 31, 1_000_003])
    }

    var description: String { "seed \(seed), length \(length), hashes modulo \(collisions)" }

    /// The choices of one operation: each has its own, so that one operation changes nothing for another.
    func choices(_ operation: UInt64) -> Random { Random(seed: seed &+ operation &* 0x9E37_79B9_7F4A_7C15) }

    func steps(_ random: inout Random) -> Int { random.number(0...40) }

    /// Values with repeats, so that look-ups hit and miss.
    func values(_ random: inout Random) -> [Int] { (0..<length).map { _ in value(&random) } }

    func value(_ random: inout Random) -> Int { random.number(0...max(4, length * 2)) }

    /// A few values: what one step adds or removes.
    func few(_ random: inout Random) -> [Int] { (0..<random.number(0...5)).map { _ in value(&random) } }
}

/// A value whose hash collides with that of others.
struct Key: Hashable, Comparable, CustomStringConvertible {
    let value: Int
    let bucket: Int

    init(_ value: Int, _ input: Input) {
        self.value = value
        bucket = value % input.collisions
    }

    static func == (left: Key, right: Key) -> Bool { left.value == right.value }
    static func < (left: Key, right: Key) -> Bool { left.value < right.value }
    func hash(into hasher: inout Hasher) { hasher.combine(bucket) }
    var description: String { "k\(value)" }
}

struct Log {
    private var lines: [String] = []
    mutating func add(_ items: Any...) { lines.append(items.map { "\($0)" }.joined(separator: " ")) }
    var text: String { lines.joined(separator: "\n") }
}

/// The JSON of a value, and whether it reads back as itself.
func coded<Value: Codable & Equatable>(_ value: Value) -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    do {
        let data = try encoder.encode(value)
        let back = try JSONDecoder().decode(Value.self, from: data)
        return "\(String(decoding: data, as: UTF8.self)) reads back \(back == value)"
    } catch {
        return "throws \(type(of: error))"
    }
}

/// What reading a JSON text gives.
func read<Value: Decodable>(_ type: Value.Type, _ json: String, _ show: (Value) -> String) -> String {
    do { return try show(JSONDecoder().decode(type, from: Data(json.utf8))) } catch { return "throws \(Swift.type(of: error))" }
}

/// A list in brackets, or a type name around one, with its items sorted: for what has no promised order.
func unordered(_ text: String) -> String {
    guard let open = text.firstIndex(of: "["), let close = text.lastIndex(of: "]"), open < close else { return text }
    let items = text[text.index(after: open)..<close].components(separatedBy: ", ").sorted()
    return text[...open] + items.joined(separator: ", ") + text[close...]
}

func hashed<Value: Hashable>(_ value: Value) -> Int {
    var hasher = Hasher()
    value.hash(into: &hasher)
    return hasher.finalize()
}
