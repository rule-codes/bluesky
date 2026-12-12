public import HTTP
import HTTP_Router
import HTTP_Router_Form
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Bluesky.App.Video.API.Job: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "xrpc/app.bsky.video.getJobStatus"
        HTTP.Query.form(Bluesky.App.Video.Job.Lookup.self)
    }
}
