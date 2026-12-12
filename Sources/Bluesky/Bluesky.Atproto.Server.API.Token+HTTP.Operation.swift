public import HTTP
import HTTP_Router
import HTTP_Router_Form
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.Atproto.Server.API.Token: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "xrpc/com.atproto.server.getServiceAuth"
        HTTP.Query.form(Bluesky.Atproto.Server.Token.Request.self)
    }
}
