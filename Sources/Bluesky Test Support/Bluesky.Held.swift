import Bluesky
import Synchronization

extension Bluesky {
    final class Held<Value: Sendable>: Sendable {
        let value: Mutex<Value>

        init(_ value: Value) {
            self.value = Mutex(value)
        }
    }
}
