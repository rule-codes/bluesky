public import Form
public import JSON

extension Bluesky.Atproto {
    @frozen public struct CID: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Bluesky.Atproto.CID: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(rawValue: value)
    }
}

extension Bluesky.Atproto.CID: LosslessStringConvertible {
    public init(_ description: String) {
        self.init(rawValue: description)
    }

    public var description: String { rawValue }
}

extension Bluesky.Atproto.CID: JSON.Coded, Form.Coded {}
