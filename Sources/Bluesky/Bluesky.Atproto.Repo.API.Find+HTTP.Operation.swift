public import HTTP
import HTTP_Router
import HTTP_Router_Form
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.Atproto.Repo.API.Find: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "xrpc/com.atproto.repo.getRecord"
        HTTP.Query.form(Bluesky.Atproto.Repo.Record.Lookup.self)
    }
}
