public import JSON

extension Bluesky.Atproto.Server.Session.Document {
    @frozen public struct Coder: Sendable {
        public init() {}
    }
}

extension Bluesky.Atproto.Server.Session.Document.Coder: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Bluesky.Atproto.Server.Session.Document
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Bluesky.Atproto.Server.Session.Document {
        var server: String?
        var read = false
        try Self.members(of: &input) { (key: String, input: inout JSON.Span.Stream) throws(JSON.Error) in
            guard key == "service", !read, input.peek() == UInt8(ascii: "[") else { return try input.skip() }
            read = true
            try Self.elements(of: &input) { (input: inout JSON.Span.Stream) throws(JSON.Error) in
                guard input.peek() == UInt8(ascii: "{") else { return try input.skip() }
                var texts: [String: String] = [:]
                try Self.members(of: &input) { (key: String, input: inout JSON.Span.Stream) throws(JSON.Error) in
                    if texts[key] == nil, input.peek() == UInt8(ascii: "\"") {
                        texts[key] = try JSON.String().parse(&input)
                    } else {
                        try input.skip()
                    }
                }
                guard let id = texts["id"], id.hasSuffix(Bluesky.Atproto.Server.Session.Document.service) else { return }
                server = texts["serviceEndpoint"]
            }
        }
        return Bluesky.Atproto.Server.Session.Document(server: server)
    }

    public func serialize(_ output: borrowing Bluesky.Atproto.Server.Session.Document, into buffer: inout [UInt8]) throws(JSON.Error) {
        guard let server = output.server else { return buffer.append(contentsOf: #"{"service":[]}"#.utf8) }
        buffer.append(contentsOf: #"{"service":[{"id":"#.utf8)
        try JSON.String().serialize(Bluesky.Atproto.Server.Session.Document.service, into: &buffer)
        buffer.append(contentsOf: #","type":"AtprotoPersonalDataServer","serviceEndpoint":"#.utf8)
        try JSON.String().serialize(server, into: &buffer)
        buffer.append(contentsOf: "}]}".utf8)
    }
}

extension Bluesky.Atproto.Server.Session.Document.Coder {
    static func members(
        of input: inout JSON.Span.Stream,
        _ body: (String, inout JSON.Span.Stream) throws(JSON.Error) -> Void
    ) throws(JSON.Error) {
        try input.expect(.objectStart)
        if input.peek() == UInt8(ascii: "}") { return try input.expect(.objectEnd) }
        while true {
            try input.expect(.string)
            let key = try input.string()
            try input.expect(.colon)
            try body(key, &input)
            switch try input.next() {
            case .comma: continue
            case .objectEnd: return
            default: throw .invalidSyntax(message: "expected ',' or '}' in an object", location: input.position().location)
            }
        }
    }

    static func elements(
        of input: inout JSON.Span.Stream,
        _ body: (inout JSON.Span.Stream) throws(JSON.Error) -> Void
    ) throws(JSON.Error) {
        try input.expect(.arrayStart)
        if input.peek() == UInt8(ascii: "]") { return try input.expect(.arrayEnd) }
        while true {
            try body(&input)
            switch try input.next() {
            case .comma: continue
            case .arrayEnd: return
            default: throw .invalidSyntax(message: "expected ',' or ']' in an array", location: input.position().location)
            }
        }
    }
}
