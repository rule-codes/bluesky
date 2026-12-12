public import IETF_RFC_3986

extension Bluesky.Atproto.Server {
    public static var entry: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://bsky.social") }
}

extension Bluesky.Atproto.Server.Session {
    public var origin: IETF.RFC.`3986`.URI {
        guard var server, !server.isEmpty else { return Bluesky.Atproto.Server.entry }
        while server.hasSuffix("/") { server.removeLast() }
        return IETF.RFC.`3986`.URI(unchecked: server)
    }

    public var audience: Bluesky.Atproto.DID? {
        var host = origin.value
        for scheme in ["https://", "http://"] where host.hasPrefix(scheme) {
            host.removeFirst(scheme.count)
        }
        return Bluesky.Atproto.DID("did:web:" + host)
    }
}
