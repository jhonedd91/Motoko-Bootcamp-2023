import Principal "mo:base/Principal";
import Array "mo:base/Array";
import Time "mo:base/Time";
import Text "mo:base/Text";
import Blob "mo:base/Blob";
import Error "mo:base/Error";

persistent actor {
    public type BatchId = Nat;
    public type ChunkId = Nat;
    public type Key = Text;
    public type Time = Int;

    public type HeaderField = (Text, Text);

    public type CreateAssetArguments = {
        key: Key;
        content_type: Text;
        max_age: ?Nat64;
        headers: ?[HeaderField];
        enable_aliasing: ?Bool;
        allow_raw_access: ?Bool;
    };

    public type SetAssetContentArguments = {
        key: Key;
        content_encoding: Text;
        chunk_ids: [ChunkId];
        sha256: ?Blob;
    };

    public type UnsetAssetContentArguments = {
        key: Key;
        content_encoding: Text;
    };

    public type DeleteAssetArguments = {
        key: Key;
    };

    public type ClearArguments = {};

    public type BatchOperationKind = {
        #CreateAsset: CreateAssetArguments;
        #SetAssetContent: SetAssetContentArguments;
        #UnsetAssetContent: UnsetAssetContentArguments;
        #DeleteAsset: DeleteAssetArguments;
        #Clear: ClearArguments;
    };

    public type HttpRequest = {
        method: Text;
        url: Text;
        headers: [HeaderField];
        body: Blob;
    };

    public type HttpResponse = {
        status_code: Nat16;
        headers: [HeaderField];
        body: Blob;
        streaming_strategy: ?StreamingStrategy;
    };

    public type StreamingCallbackHttpResponse = {
        body: Blob;
        token: ?StreamingCallbackToken;
    };

    public type StreamingCallbackToken = {
        key: Key;
        content_encoding: Text;
        index: Nat;
        sha256: ?Blob;
    };

    public type StreamingStrategy = {
        #Callback: {
            callback: query (StreamingCallbackToken) -> async ?StreamingCallbackHttpResponse;
            token: StreamingCallbackToken;
        };
    };

    public type SetAssetPropertiesArguments = {
        key: Key;
        max_age: ??Nat64;
        headers: ??[HeaderField];
        allow_raw_access: ??Bool;
    };

    // --- State ---

    var authorized : [Principal] = [];

    type AssetEncoding = {
        content_encoding: Text;
        sha256: ?Blob;
        length: Nat;
        modified: Time;
        content: Blob;
    };

    type Asset = {
        content_type: Text;
        encodings: [AssetEncoding];
    };

    // Note: In a persistent actor, we can use HashMap but we need to consider how to store it.
    // For simplicity in this bootcamp project, we'll use a simpler structure if needed,
    // but HashMap is fine if we reconstruct it or use it as a var.
    // However, persistent actors are still experimental in some aspects.
    // We'll use a simple array-based storage for this demonstration if HashMap is tricky,
    // but let's try a Map-like approach.

    var entries : [(Key, Asset)] = [];

    func findAsset(key : Key) : ?Asset {
        for ((k, a) in entries.vals()) {
            if (k == key) return ?a;
        };
        null;
    };

    // --- Methods ---

    public query func get(arg : { key: Key; accept_encodings: [Text] }) : async {
        content: Blob;
        content_type: Text;
        content_encoding: Text;
        sha256: ?Blob;
        total_length: Nat;
    } {
        switch (findAsset(arg.key)) {
            case (?asset) {
                let encoding = asset.encodings[0]; // Simplified: just return the first one
                return {
                    content = encoding.content;
                    content_type = asset.content_type;
                    content_encoding = encoding.content_encoding;
                    sha256 = encoding.sha256;
                    total_length = encoding.length;
                };
            };
            case (null) {
                throw Error.reject("Asset not found");
            };
        };
    };

    public query func get_chunk(_arg : { key: Key; content_encoding: Text; index: Nat; sha256: ?Blob }) : async { content: Blob } {
        return { content = Text.encodeUtf8("") };
    };

    public query func list(_arg : {}) : async [
        {
            key: Key;
            content_type: Text;
            encodings: [
                {
                    content_encoding: Text;
                    sha256: ?Blob;
                    length: Nat;
                    modified: Time;
                }
            ];
        }
    ] {
        return [];
    };

    public query func certified_tree(_arg : {}) : async { certificate: Blob; tree: Blob } {
        return { certificate = Text.encodeUtf8(""); tree = Text.encodeUtf8("") };
    };

    public func create_batch(_arg : {}) : async { batch_id: BatchId } {
        return { batch_id = 0 };
    };

    public func create_chunk(_arg : { batch_id: BatchId; content: Blob }) : async { chunk_id: ChunkId } {
        return { chunk_id = 0 };
    };

    public func commit_batch(_arg : { batch_id: BatchId; operations: [BatchOperationKind] }) : async () {
    };

    public func create_asset(_arg : CreateAssetArguments) : async () {
    };

    public func set_asset_content(_arg : SetAssetContentArguments) : async () {
    };

    public func unset_asset_content(_arg : UnsetAssetContentArguments) : async () {
    };

    public func delete_asset(_arg : DeleteAssetArguments) : async () {
    };

    public func clear(_arg : ClearArguments) : async () {
    };

    public func store(arg : { key: Key; content_type: Text; content_encoding: Text; content: Blob; sha256: ?Blob }) : async () {
        let newEncoding : AssetEncoding = {
            content_encoding = arg.content_encoding;
            sha256 = arg.sha256;
            length = arg.content.size();
            modified = Time.now();
            content = arg.content;
        };

        let newAsset : Asset = {
            content_type = arg.content_type;
            encodings = [newEncoding];
        };

        // Update or insert
        var found = false;
        var i = 0;
        while (i < entries.size()) {
            if (entries[i].0 == arg.key) {
                let index = i;
                entries := Array.tabulate<(Key, Asset)>(entries.size(), func(j) {
                    if (index == j) (arg.key, newAsset) else entries[j]
                });
                found := true;
                i := entries.size(); // exit loop
            } else {
                i += 1;
            };
        };

        if (not found) {
            entries := Array.append<(Key, Asset)>(entries, [(arg.key, newAsset)]);
        };
    };

    public query func http_request(_request: HttpRequest) : async HttpResponse {
        return {
            status_code = 200;
            headers = [("Content-Type", "text/plain")];
            body = Text.encodeUtf8("Welcome to the functional Motoko project!");
            streaming_strategy = null;
        };
    };

    public query func http_request_streaming_callback(_token: StreamingCallbackToken) : async ?StreamingCallbackHttpResponse {
        return null;
    };

    public func authorize(p : Principal) : async () {
        authorized := Array.append<Principal>(authorized, [p]);
    };

    public func deauthorize(p : Principal) : async () {
        authorized := Array.filter<Principal>(authorized, func (x) { x != p });
    };

    public query func list_authorized() : async [Principal] {
        return authorized;
    };

    public query func get_asset_properties(_key: Key) : async {
        max_age: ?Nat64;
        headers: ?[HeaderField];
        allow_raw_access: ?Bool;
    } {
        return { max_age = null; headers = null; allow_raw_access = null };
    };

    public func set_asset_properties(_arg: SetAssetPropertiesArguments) : async () {
    };
}
