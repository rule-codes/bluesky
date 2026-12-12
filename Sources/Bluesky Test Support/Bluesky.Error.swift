public import Bluesky

extension Bluesky.Error {
    public static var authentication: Self {
        Self(error: "AuthenticationRequired", message: "Invalid identifier or password")
    }

    public static var missing: Self {
        Self(error: Bluesky.Atproto.Repo.Record.Lookup.missing, message: "Could not locate record")
    }

    public static func invalid(_ message: String) -> Self {
        Self(error: "InvalidRequest", message: message)
    }
}
