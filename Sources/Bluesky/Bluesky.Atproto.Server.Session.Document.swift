public import JSON

extension Bluesky.Atproto.Server.Session {
    @frozen public struct Document: Hashable, Sendable {
        public var server: String?

        public init(server: String?) {
            self.server = server
        }
    }
}

extension Bluesky.Atproto.Server.Session.Document {
    static let service = "#atproto_pds"
}

extension Bluesky.Atproto.Server.Session.Document: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        guard let server = value.server else { return .object([("service", .array([]))]) }
        let service: JSON = .object([("id", .string(service)), ("type", "AtprotoPersonalDataServer"), ("serviceEndpoint", .string(server))])
        return .object([("service", .array([service]))])
    }

    public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        try deserialize(try JSON.deserialize(events: &events))
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        guard json.isObject else { throw .typeMismatch(expected: "object", got: "a value of another kind") }
        var server: String?
        for service in json["service"].array ?? [] {
            guard let id = try? String.deserialize(service["id"]), id.hasSuffix(Self.service) else { continue }
            server = try? String.deserialize(service["serviceEndpoint"])
        }
        return Self(server: server)
    }
}

extension Bluesky.Atproto.Server.Session.Document: JSON.Coded {
    public static var coder: JSON.Serialized<Self> { JSON.Serialized() }
}
