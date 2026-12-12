public import HTTP
import HTTP_Router
import HTTP_Router_Form
public import HTTP_Router_Interface
import IETF_RFC_9110

extension Bluesky.App.Video.API.Send: HTTP.Acknowledged {
    public static var route: HTTP.Route<Input> {
        .post
        "xrpc/app.bsky.video.uploadPart"
        HTTP.Query.form(Bluesky.App.Video.Parts.Part.self)
        HTTP.Header.Exact(.contentType, HTTP.Field.Value(unchecked: Bluesky.App.Video.Parts.Part.type))
        HTTP.Body.Bytes()
    }
}
