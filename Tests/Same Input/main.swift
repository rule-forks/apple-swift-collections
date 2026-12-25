// The test of equal input of rule F18: `rule codes fork input` builds this program over Apple's swift-collections and
// over this fork, and compares what both say about the same inputs. It uses only the original's public API.
Same(
    make: Input.init,
    show: \.description,
    operations: [
        ("Deque", { Sequences.deque($0) }),
        ("RigidDeque", { Sequences.rigidDeque($0) }),
        ("UniqueDeque", { Sequences.uniqueDeque($0) }),
        ("Heap", { Priorities.heap($0) }),
        ("OrderedSet", { Ordered.set($0) }),
        ("OrderedDictionary", { Ordered.dictionary($0) }),
        ("TreeSet", { Trees.set($0) }),
        ("TreeDictionary", { Trees.dictionary($0) }),
        ("BitArray", { Bits.array($0) }),
        ("BitSet", { Bits.set($0) }),
        ("RigidArray", { Arrays.rigid($0) }),
        ("UniqueArray", { Arrays.unique($0) }),
        ("TrailingArray and UniqueBox", { Cells.trailing($0) }),
        ("a broken precondition", { Preconditions.broken($0) }),
    ]
).run()
