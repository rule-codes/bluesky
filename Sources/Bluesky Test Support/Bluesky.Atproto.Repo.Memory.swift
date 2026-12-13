import Bluesky
import IETF_RFC_9110

extension Bluesky.Atproto.Repo {
    actor Memory {
        let did: Bluesky.Atproto.DID
        var records: [Bluesky.Atproto.Repo.Record.Lookup: Bluesky.Atproto.Repo.Record] = [:]

        init(of did: Bluesky.Atproto.DID) {
            self.did = did
        }
    }
}

extension Bluesky.Atproto.Repo.Memory {
    func create(_ creation: Bluesky.Atproto.Repo.Record.Creation) throws(Bluesky.Failure) -> Bluesky.Atproto.Repo.Record {
        guard creation.repo == did else { throw .refused(.invalid("Could not find repo: \(creation.repo)"), .badRequest) }
        let key = creation.key ?? Bluesky.Atproto.TID(microseconds: UInt64(records.count + 1), clock: 0)
        let lookup = Bluesky.Atproto.Repo.Record.Lookup(repo: did, collection: creation.collection, key: key)
        guard records[lookup] == nil else { throw .refused(.invalid("Record already exists"), .badRequest) }
        let record = Bluesky.Atproto.Repo.Record(did: did, collection: creation.collection, key: key, cid: Bluesky.Atproto.CID("bafyrei\(records.count + 1)"))
        records[lookup] = record
        return record
    }

    func find(_ lookup: Bluesky.Atproto.Repo.Record.Lookup) throws(Bluesky.Failure) -> Bluesky.Atproto.Repo.Record {
        guard let record = records[lookup] else { throw .refused(.missing, .badRequest) }
        return record
    }
}
