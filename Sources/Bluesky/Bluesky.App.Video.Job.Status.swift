import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video.Job {
    @Coded
    @frozen public struct Status: JSON.Coded, Hashable, Sendable {
        @Named("jobStatus")
        public var job: Bluesky.App.Video.Job

        public init(job: Bluesky.App.Video.Job) {
            self.job = job
        }
    }
}
