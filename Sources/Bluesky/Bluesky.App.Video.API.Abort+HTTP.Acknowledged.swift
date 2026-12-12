public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.App.Video.API.Abort: HTTP.Acknowledged {
    public static var route: HTTP.Route<Input> {
        .post
        "xrpc/app.bsky.video.abortUpload"
        HTTP.Body.json(Bluesky.App.Video.Parts.End.self)
    }
}
