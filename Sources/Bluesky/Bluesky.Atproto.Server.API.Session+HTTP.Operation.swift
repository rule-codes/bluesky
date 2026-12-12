public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.Atproto.Server.API.Session: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "xrpc/com.atproto.server.createSession"
        HTTP.Body.json(Bluesky.Atproto.Server.Session.Creation.self)
    }
}
