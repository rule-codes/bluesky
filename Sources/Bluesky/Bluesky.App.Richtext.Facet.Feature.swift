public import JSON

extension Bluesky.App.Richtext.Facet {
    @frozen public enum Feature: Hashable, Sendable {
        case link(String)
        case mention(Bluesky.Atproto.DID)
        case tag(String)
    }
}

extension Bluesky.App.Richtext.Facet.Feature: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        switch value {
        case .link(let uri): .object([("$type", .string(Kind.link.rawValue)), ("uri", .string(uri))])
        case .mention(let did): .object([("$type", .string(Kind.mention.rawValue)), ("did", .string(did.description))])
        case .tag(let tag): .object([("$type", .string(Kind.tag.rawValue)), ("tag", .string(tag))])
        }
    }

    public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        try deserialize(try JSON.deserialize(events: &events))
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let text = try String.deserialize(json["$type"])
        switch Kind(rawValue: text) {
        case .link: return .link(try String.deserialize(json["uri"]))
        case .tag: return .tag(try String.deserialize(json["tag"]))

        case .mention:
            let did = try String.deserialize(json["did"])
            guard let did = Bluesky.Atproto.DID(rawValue: did) else { throw .typeMismatch(expected: "DID", got: "a text that is not one") }
            return .mention(did)

        case nil:
            throw .typeMismatch(expected: "a link, a mention or a tag", got: text)
        }
    }
}

extension Bluesky.App.Richtext.Facet.Feature: JSON.Coded {
    public static var coder: JSON.Serialized<Self> { JSON.Serialized() }
}
