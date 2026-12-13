public import Bluesky

extension Bluesky.Atproto.Repo.API {
    public static func holding(of did: Bluesky.Atproto.DID) -> Self {
        let memory = Bluesky.Atproto.Repo.Memory(of: did)
        return Self(
            create: { input throws(Bluesky.Failure) in try await memory.create(input.creation) },
            find: { input throws(Bluesky.Failure) in try await memory.find(input.lookup) }
        )
    }
}
