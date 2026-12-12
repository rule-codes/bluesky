public import Bluesky
public import HTTP
public import HTTP_Router
import HTTP_Router_Interface

extension Bluesky.API {
    public static func holding(_ session: Bluesky.Atproto.Server.Session, password: String, part: Int = 5 * 1_048_576) -> Self {
        Self(
            server: .holding(session, password: password),
            repo: .holding(of: session.did),
            video: .holding(of: session.did, part: part)
        )
    }

    public static func served(_ api: Bluesky.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
