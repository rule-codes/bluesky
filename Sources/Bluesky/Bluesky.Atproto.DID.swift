public import Form
public import JSON

extension Bluesky.Atproto {
    @frozen public struct DID: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init?(rawValue: String) {
            let bytes = rawValue.utf8
            guard bytes.count <= 2048,
                let first = bytes.firstIndex(of: UInt8(ascii: ":")),
                bytes[..<first].elementsEqual("did".utf8)
            else { return nil }
            let rest = bytes[bytes.index(after: first)...]
            guard let second = rest.firstIndex(of: UInt8(ascii: ":")) else { return nil }
            let method = rest[..<second]
            let identifier = rest[rest.index(after: second)...]
            guard !method.isEmpty, method.allSatisfy({ $0 >= UInt8(ascii: "a") && $0 <= UInt8(ascii: "z") }) else { return nil }
            guard let last = identifier.last, last != UInt8(ascii: ":"), last != UInt8(ascii: "%") else { return nil }
            guard identifier.allSatisfy({ Self.admits($0) }) else { return nil }
            self.rawValue = rawValue
        }
    }
}

extension Bluesky.Atproto.DID {
    public init(unchecked rawValue: String) {
        self.rawValue = rawValue
    }
}

extension Bluesky.Atproto.DID: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }

    public var description: String { rawValue }
}

extension Bluesky.Atproto.DID {
    static func admits(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "0")...UInt8(ascii: "9"): true
        case UInt8(ascii: "."), UInt8(ascii: "_"), UInt8(ascii: ":"), UInt8(ascii: "%"), UInt8(ascii: "-"): true
        default: false
        }
    }
}

extension Bluesky.Atproto.DID: JSON.Coded, Form.Coded {}
