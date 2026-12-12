public import JSON

extension Bluesky.App.Video.Job {
    @frozen public struct State: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Bluesky.App.Video.Job.State {
    public static let created = Self(rawValue: "JOB_STATE_CREATED")

    public static let completed = Self(rawValue: "JOB_STATE_COMPLETED")

    public static let failed = Self(rawValue: "JOB_STATE_FAILED")
}

extension Bluesky.App.Video.Job.State: JSON.Coded {}
