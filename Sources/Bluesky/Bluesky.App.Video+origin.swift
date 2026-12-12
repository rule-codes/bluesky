public import IETF_RFC_3986

extension Bluesky.App.Video {
    public static var origin: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://" + host) }

    public static var audience: Bluesky.Atproto.DID { Bluesky.Atproto.DID(unchecked: "did:web:" + host) }
}
