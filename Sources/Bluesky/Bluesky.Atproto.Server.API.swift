public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Bluesky.Atproto.Server {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            func session(_ creation: Bluesky.Atproto.Server.Session.Creation) async throws(Bluesky.Failure) -> Bluesky.Atproto.Server.Session

            func token(_ request: Bluesky.Atproto.Server.Token.Request) async throws(Bluesky.Failure) -> Bluesky.Atproto.Server.Token
        }
    }
}

extension Bluesky.Atproto.Server.API: HTTP.Interface {}
