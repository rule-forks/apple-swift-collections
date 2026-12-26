# swift-collections

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `apple/swift-collections`. Not affiliated with `apple`.

The API of Apple's [swift-collections](https://github.com/apple/swift-collections) 1.7.8, over rule.codes' packages. A part that rule.codes' packages do not give holds Apple's code, and the table says why.

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The modules keep their names.

| Module | What gives it here |
|---|---|
| `BasicContainers`: `RigidArray`, `UniqueArray` | `RigidArray` holds a bounded linear buffer of [buffer](https://github.com/rule-codes/buffer), and `UniqueArray` a `RigidArray` that it grows |
| `BasicContainers`: `RigidSet`, `UniqueSet`, `RigidDictionary`, `UniqueDictionary`, behind the trait `UnstableHashedContainers` | Apple's code. [set](https://github.com/rule-codes/set) and [dictionary](https://github.com/rule-codes/dictionary) hold move-only elements too, but side by side with an index beside them; Apple's keep each element at its place in the hash table, and their API shows that table's scale, storage and probe lengths |
| `BitCollections` | a `BitArray` that holds a `Bit.Vector.Dynamic` of [bit](https://github.com/rule-codes/bit), and a `BitSet` that holds a `Bitset` of [bitset](https://github.com/rule-codes/bitset) |
| `DequeModule` | `RigidDeque` holds a bounded ring of [buffer](https://github.com/rule-codes/buffer), `UniqueDeque` a `RigidDeque` that it grows, and `Deque` a `UniqueDeque` in a box of [ownership](https://github.com/rule-codes/ownership), copied when it is written while shared |
| `HeapModule` | a wrapper that holds a `Heap.DoubleEnded` of [heap](https://github.com/rule-codes/heap), copied when it is written while shared |
| `HashTreeCollections` | `TreeSet` and `TreeDictionary` hold the persistent set of [set](https://github.com/rule-codes/set) and the persistent dictionary of [dictionary](https://github.com/rule-codes/dictionary), which stand on [hash-trie](https://github.com/rule-codes/hash-trie); an index is the location of its element in the trie |
| `OrderedCollections` | `OrderedSet` over the ordered set of [set](https://github.com/rule-codes/set), copied when it is written while shared; `OrderedDictionary` holds an `OrderedSet` of its keys beside an array of its values, as Apple's does |
| `TrailingElementsModule` | wrappers that hold a `Storage.Headed` of [storage](https://github.com/rule-codes/storage) over the memory of [memory](https://github.com/rule-codes/memory), with the elements one header stride behind the header |
| `ContainersPreview`: `UniqueBox` | a `UniqueBox` holds a `Unique` cell of [ownership](https://github.com/rule-codes/ownership) |
| `ContainersPreview`: the `Container`, `Producer` and `Drain` protocols and what conforms to them, behind the trait `UnstableContainersPreview` | Apple's code. They are Apple's own model of containers, which may change in any version; no rule.codes package is built on it |
| `SpanPreview`: `InputSpan`, behind the trait `UnstableContainersPreview` | Apple's code. It is a view built on compiler built-ins that stands in for one the standard library does not have yet, and no rule.codes package holds one |
| `_RopeModule`: `Rope`, `BigString` | Apple's code. Apple's underscore marks it as no public API, and rule.codes has no rope and nothing that needs one |
| `SortedCollections`: `SortedSet`, `SortedDictionary`, behind the trait `UnstableSortedCollections` | Apple's code. Apple's B-tree, which may change in any version; rule.codes has no sorted collection and nothing that needs one |
| `InternalCollectionsUtilities` | Apple's code, without what no module uses any more |
| `Collections` | Apple's code: it re-exports the modules above |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-collections", from: "1.7.8")
.product(name: "Collections", package: "swift-collections")

// This fork
.package(url: "https://github.com/rule-forks/swift-collections", branch: "main")
.product(name: "Collections", package: "swift-collections")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the upstream's name here, so the `package:` names stay. Where another dependency still takes `https://github.com/apple/swift-collections`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/apple/swift-collections --mirror https://github.com/rule-forks/swift-collections
swift package config set-mirror --original https://github.com/apple/swift-collections.git --mirror https://github.com/rule-forks/swift-collections
```

A scratch package on Linux with Swift 6.4.4 that also takes Apple's swift-async-algorithms proved these lines on 25 December 2026: with the mirrors it builds and runs. Without it the build still passes, with a warning that the two addresses have one identity, which SwiftPM says will become an error.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4.

The traits `UnstableContainersPreview`, `UnstableHashedContainers` and `UnstableSortedCollections` are off by default, as in Apple's package.

Every test file of Apple's that is here is unchanged.

The fork's own tests, in `Fork Tests`, cover what Apple's tests do not reach.

The fork's check also gives this package and Apple's 1.7.8 the same input, made from a seed, and compares what comes out (`Tests/Same Input`, run by `rule codes fork input`).

No rule.codes package depends on this one.

## What differs from swift-collections

- compile `Tests/OrderedCollectionsTests/HashTable/HashTableTests.swift`: its 22 tests are of `_HashTable`, the hash table inside Apple's module. Members are found through [hash-table](https://github.com/rule-codes/hash-table) here, so that type is gone; the tests are of internals, not of the API.
- slower `HashTreeCollections.TreeDictionary.insert`: about 2.2 times Apple's allocations in the benchmarks that fill or edit a tree, for `TreeSet` too: a node of [hash-trie](https://github.com/rule-codes/hash-trie) holds an array that grows as it fills.
- slower `HeapModule.Heap.popMin`: a heap that another value shares allocates twice where Apple's allocates once, and `popMax` too: the copy is a box from [ownership](https://github.com/rule-codes/ownership) and the buffer in it.
- slower `OrderedCollections.OrderedSet.formSymmetricDifference`: about twice Apple's allocations and instructions with an array of 1,024 on Linux: the set's members and its [hash-table](https://github.com/rule-codes/hash-table) grow in storage of their own.
- slower `HashTreeCollections.TreeSet.union`: a set operation on two trees that share no storage takes up to about 5 times Apple's instructions on Linux, and `model diffing` about 4 times, for `intersection`, `subtracting` and `symmetricDifference` too: the walk compares node by node in arrays that are read without unsafe pointers.
- slower `HashTreeCollections.TreeDictionary.subscript(_:)`: a change in place takes about twice Apple's instructions on Linux: the value is taken out of its node and put back, so the way to it is walked twice.
- slower `HashTreeCollections.TreeDictionary.index(forKey:)`: about 2.8 times Apple's instructions on Linux, of which a plain lookup of the key is 2.4: the trie is [hash-trie](https://github.com/rule-codes/hash-trie)'s, whose nodes are arrays that are read without unsafe pointers.
- slower `HashTreeCollections.TreeDictionary.subscript(Index)`: an index holds its way down the trie and no pointer into it, so each read walks from the root: about 8 times Apple's instructions for the read alone, and about 2.3 times in a loop over `indices`, for `TreeSet` too.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, tests and the code marked above as Apple's are Apple's and the Swift project authors', under the Apache 2.0 licence with Runtime Library Exception in `LICENSE-APACHE`. Each file that comes from the upstream keeps its header, and a changed one says so.
