public import JSON

extension Bluesky.App.Richtext.Facet.Feature {
    @frozen public struct Coder: Sendable {
        public init() {}
    }
}

extension Bluesky.App.Richtext.Facet.Feature.Coder: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Bluesky.App.Richtext.Facet.Feature
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Bluesky.App.Richtext.Facet.Feature {
        var texts: [String: String] = [:]
        try input.expect(.objectStart)
        if input.peek() == UInt8(ascii: "}") {
            try input.expect(.objectEnd)
        } else {
            members: while true {
                try input.expect(.string)
                let key = try input.string()
                try input.expect(.colon)
                if texts[key] == nil, input.peek() == UInt8(ascii: "\"") {
                    texts[key] = try JSON.String().parse(&input)
                } else {
                    try input.skip()
                }
                switch try input.next() {
                case .comma: continue
                case .objectEnd: break members
                default: throw .invalidSyntax(message: "expected ',' or '}' in an object", location: input.position().location)
                }
            }
        }
        return try Self.feature(texts)
    }

    public func serialize(_ output: borrowing Bluesky.App.Richtext.Facet.Feature, into buffer: inout [UInt8]) throws(JSON.Error) {
        let (kind, key, text): (Bluesky.App.Richtext.Facet.Feature.Kind, String, String) =
            switch copy output {
            case .link(let uri): (.link, "uri", uri)
            case .mention(let did): (.mention, "did", did.description)
            case .tag(let tag): (.tag, "tag", tag)
            }
        buffer.append(contentsOf: #"{"$type":"#.utf8)
        try JSON.String().serialize(kind.rawValue, into: &buffer)
        buffer.append(UInt8(ascii: ","))
        try JSON.String().serialize(key, into: &buffer)
        buffer.append(UInt8(ascii: ":"))
        try JSON.String().serialize(text, into: &buffer)
        buffer.append(UInt8(ascii: "}"))
    }
}

extension Bluesky.App.Richtext.Facet.Feature.Coder {
    static func feature(_ texts: [String: String]) throws(JSON.Error) -> Bluesky.App.Richtext.Facet.Feature {
        guard let type = texts["$type"] else { throw .missingKey("$type") }
        switch Bluesky.App.Richtext.Facet.Feature.Kind(rawValue: type) {
        case .link: return .link(try text("uri", in: texts))
        case .tag: return .tag(try text("tag", in: texts))

        case .mention:
            guard let did = Bluesky.Atproto.DID(rawValue: try text("did", in: texts)) else {
                throw .typeMismatch(expected: "DID", got: "a text that is not one")
            }
            return .mention(did)

        case nil:
            throw .typeMismatch(expected: "a link, a mention or a tag", got: type)
        }
    }

    static func text(_ key: String, in texts: [String: String]) throws(JSON.Error) -> String {
        guard let text = texts[key] else { throw .missingKey(key) }
        return text
    }
}
