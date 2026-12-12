public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Bluesky.App.Video {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            func limits() async throws(Bluesky.Failure) -> Bluesky.App.Video.Limits

            func upload(_ upload: Bluesky.App.Video.Upload, _ video: [Byte]) async throws(Bluesky.Failure) -> Bluesky.App.Video.Job

            func start(_ start: Bluesky.App.Video.Parts.Start) async throws(Bluesky.Failure) -> Bluesky.App.Video.Parts

            func send(_ part: Bluesky.App.Video.Parts.Part, _ bytes: [Byte]) async throws(Bluesky.Failure)

            func finish(_ end: Bluesky.App.Video.Parts.End) async throws(Bluesky.Failure) -> Bluesky.App.Video.Job.Status

            func abort(_ end: Bluesky.App.Video.Parts.End) async throws(Bluesky.Failure)

            func job(_ lookup: Bluesky.App.Video.Job.Lookup) async throws(Bluesky.Failure) -> Bluesky.App.Video.Job.Status
        }
    }
}

extension Bluesky.App.Video.API: HTTP.Interface {}
