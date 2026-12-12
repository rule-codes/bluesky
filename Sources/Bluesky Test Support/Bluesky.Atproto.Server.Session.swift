public import Bluesky

extension Bluesky.Atproto.Server.Session {
    public static var invented: Self {
        Self(
            did: Bluesky.Atproto.DID(unchecked: "did:plc:invented"),
            handle: "invented.example",
            access: "access",
            refresh: "refresh",
            confirmed: true,
            server: "https://pds.example"
        )
    }
}
