public import HTTP
import HTTP_Router
import HTTP_Router_Form
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.App.Video.API.Upload: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "xrpc/app.bsky.video.uploadVideo"
        HTTP.Query.form(Bluesky.App.Video.Upload.self)
        HTTP.Header.Exact(.contentType, HTTP.Field.Value(unchecked: Bluesky.App.Embed.Video.type))
        HTTP.Body.Bytes()
    }
}
