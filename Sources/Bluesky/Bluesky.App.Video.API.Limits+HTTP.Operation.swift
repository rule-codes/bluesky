public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.App.Video.API.Limits: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "xrpc/app.bsky.video.getUploadLimits"
    }
}
