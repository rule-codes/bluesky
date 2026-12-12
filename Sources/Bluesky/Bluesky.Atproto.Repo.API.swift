public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Bluesky.Atproto.Repo {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            func create(_ creation: Bluesky.Atproto.Repo.Record.Creation) async throws(Bluesky.Failure) -> Bluesky.Atproto.Repo.Record

            func find(_ lookup: Bluesky.Atproto.Repo.Record.Lookup) async throws(Bluesky.Failure) -> Bluesky.Atproto.Repo.Record
        }
    }
}

extension Bluesky.Atproto.Repo.API: HTTP.Interface {}
