public import Form
public import JSON

extension Bluesky.Atproto {
    @frozen public struct TID: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init?(rawValue: String) {
            let bytes = rawValue.utf8
            guard bytes.count == 13, bytes.allSatisfy({ Self.alphabet.contains($0) }), let first = bytes.first, Self.alphabet.prefix(16).contains(first)
            else { return nil }
            self.rawValue = rawValue
        }

        public init(microseconds: UInt64, clock: UInt16) {
            let value = (microseconds & ((1 << 53) - 1)) << 10 | UInt64(clock & 0x3ff)
            let alphabet = Self.alphabet
            rawValue = String(unsafeUninitializedCapacity: 13) { buffer in
                for index in 0..<13 {
                    unsafe buffer[index] = alphabet[Int((value >> (UInt64(12 - index) * 5)) & 31)]
                }
                return 13
            }
        }
    }
}

extension Bluesky.Atproto.TID {
    public init(unchecked rawValue: String) {
        self.rawValue = rawValue
    }
}

extension Bluesky.Atproto.TID: LosslessStringConvertible {
    public init?(_ description: String) {
        self.init(rawValue: description)
    }

    public var description: String { rawValue }
}

extension Bluesky.Atproto.TID {
    static let alphabet = Array("234567abcdefghijklmnopqrstuvwxyz".utf8)
}

extension Bluesky.Atproto.TID: JSON.Coded, Form.Coded {}
