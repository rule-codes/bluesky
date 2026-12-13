import Bluesky
import IETF_RFC_9110

extension Bluesky.App.Video {
    actor Memory {
        var uploads: [String: (parts: Bluesky.App.Video.Parts, size: Cardinal, taken: Set<Cardinal>)] = [:]
        var jobs: [String: Bluesky.App.Video.Job] = [:]
        var count = 0
    }
}

extension Bluesky.App.Video.Memory {
    func open(_ size: Cardinal, _ part: Cardinal) -> Bluesky.App.Video.Parts {
        count += 1
        let parts = Bluesky.App.Video.Parts(id: "upload-\(count)", size: part, count: Cardinal((UInt(size) + UInt(part) - 1) / UInt(part)))
        uploads[parts.id] = (parts, size, [])
        return parts
    }

    func take(_ part: Bluesky.App.Video.Parts.Part, _ length: Cardinal) throws(Bluesky.Failure) {
        guard let upload = uploads[part.id] else { throw .refused(.invalid("no upload \(part.id)"), .notFound) }
        guard (1...upload.parts.count).contains(part.number), length == upload.parts.length(of: part.number, in: upload.size) else {
            throw .refused(.invalid("part \(part.number) of \(length) bytes does not fit the plan"), .badRequest)
        }
        uploads[part.id]?.taken.insert(part.number)
    }

    func finish(_ id: String) throws(Bluesky.Failure) -> Bluesky.App.Video.Job.Status {
        guard let upload = uploads[id] else { throw .refused(.invalid("no upload \(id)"), .notFound) }
        guard Cardinal(UInt(upload.taken.count)) == upload.parts.count else { throw .refused(.invalid("parts are missing"), .badRequest) }
        uploads[id] = nil
        let job = Bluesky.App.Video.Job(id: "job-" + id, state: .created)
        jobs[job.id] = Bluesky.App.Video.Job(id: job.id, state: .completed, blob: Self.blob(id, upload.size))
        return Bluesky.App.Video.Job.Status(job: job)
    }

    func prepared(size: Cardinal) -> Bluesky.App.Video.Job {
        count += 1
        let id = "video-\(count)"
        let job = Bluesky.App.Video.Job(id: "job-" + id, state: .completed, blob: Self.blob(id, size))
        jobs[job.id] = job
        return job
    }

    func abort(_ id: String) {
        uploads[id] = nil
    }

    func job(_ id: String) throws(Bluesky.Failure) -> Bluesky.App.Video.Job.Status {
        guard let job = jobs[id] else { throw .refused(.invalid("no job \(id)"), .notFound) }
        return Bluesky.App.Video.Job.Status(job: job)
    }

    static func blob(_ id: String, _ size: Cardinal) -> Bluesky.Atproto.Repo.Blob {
        Bluesky.Atproto.Repo.Blob(link: Bluesky.Atproto.CID("bafkrei" + id), type: Bluesky.App.Embed.Video.type, size: size)
    }
}
