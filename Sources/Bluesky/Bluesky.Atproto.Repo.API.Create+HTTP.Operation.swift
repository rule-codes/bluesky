public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.Atproto.Repo.API.Create: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "xrpc/com.atproto.repo.createRecord"
        HTTP.Body.json(Bluesky.Atproto.Repo.Record.Creation.self)
    }
}
