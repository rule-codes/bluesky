public import Bluesky
import IETF_RFC_9110
import Synchronization

extension Bluesky.Atproto.Repo.API {
    public static func holding(of did: Bluesky.Atproto.DID) -> Self {
        let records = Bluesky.Held<[Bluesky.Atproto.Repo.Record.Lookup: Bluesky.Atproto.Repo.Record]>([:])
        return Self(
            create: { input throws(Bluesky.Failure) in
                let creation = input.creation
                guard creation.repo == did else { throw .refused(.invalid("Could not find repo: \(creation.repo)"), .badRequest) }
                return try records.value.withLock { records throws(Bluesky.Failure) in
                    let key = creation.key ?? Bluesky.Atproto.TID(microseconds: UInt64(records.count + 1), clock: 0)
                    let lookup = Bluesky.Atproto.Repo.Record.Lookup(repo: did, collection: creation.collection, key: key)
                    guard records[lookup] == nil else { throw .refused(.invalid("Record already exists"), .badRequest) }
                    let record = Bluesky.Atproto.Repo.Record(did: did, collection: creation.collection, key: key, cid: Bluesky.Atproto.CID("bafyrei\(records.count + 1)"))
                    records[lookup] = record
                    return record
                }
            },
            find: { input throws(Bluesky.Failure) in
                guard let record = records.value.withLock({ $0[input.lookup] }) else { throw .refused(.missing, .badRequest) }
                return record
            }
        )
    }
}
