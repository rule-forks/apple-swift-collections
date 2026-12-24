import Synchronization

private let _stamps = Atomic<UInt>(0)

@usableFromInline
internal func _newStamp() -> UInt {
    _stamps.wrappingAdd(1, ordering: .relaxed).newValue
}
