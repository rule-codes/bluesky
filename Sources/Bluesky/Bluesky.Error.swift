import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky {
    @Coded(nulls: .omitted)
    @frozen public struct Error: JSON.Coded, Hashable, Sendable {
        public var error: String?
        public var message: String?

        public init(error: String? = nil, message: String? = nil) {
            self.error = error
            self.message = message
        }
    }
}
