;; SportProof - NFT Authentication for Sports Equipment
;; Provides on-chain authenticity and performance verification for sports equipment

;; SIP-009 NFT Trait
(use-trait nft-trait .nft-trait.nft-trait)
(impl-trait .nft-trait.nft-trait)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-manufacturer (err u104))
(define-constant err-not-authorized (err u105))

;; Data Variables
(define-data-var last-token-id uint u0)

;; NFT Definition
(define-non-fungible-token sport-proof-nft uint)

;; Equipment metadata structure
(define-map equipment-metadata
    uint
    {
        equipment-type: (string-ascii 50),
        manufacturer: principal,
        model: (string-ascii 100),
        serial-number: (string-ascii 100),
        manufacture-date: uint,
        certification-level: (string-ascii 20)
    }
)

;; Performance data for equipment
(define-map performance-data
    uint
    {
        last-verified: uint,
        usage-hours: uint,
        performance-score: uint,
        maintenance-records: uint
    }
)

;; Authorized manufacturers
(define-map authorized-manufacturers principal bool)

;; Equipment transfer history
(define-map transfer-history
    {token-id: uint, transfer-index: uint}
    {
        from: principal,
        to: principal,
        timestamp: uint
    }
)

(define-map token-transfer-count uint uint)

;; SIP-009 Required Functions

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (some (concat "ipfs://sportproof/" (uint-to-ascii token-id))))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? sport-proof-nft token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (is-eq (some sender) (nft-get-owner? sport-proof-nft token-id)) err-not-token-owner)
        (let
            (
                (current-count (default-to u0 (map-get? token-transfer-count token-id)))
                (new-count (+ current-count u1))
            )
            (map-set transfer-history
                {token-id: token-id, transfer-index: new-count}
                {
                    from: sender,
                    to: recipient,
                    timestamp: stacks-block-height
                }
            )
            (map-set token-transfer-count token-id new-count)
        )
        (nft-transfer? sport-proof-nft token-id sender recipient)
    )
)

;; Administrative Functions

(define-public (add-authorized-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers manufacturer true))
    )
)

(define-public (remove-authorized-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-manufacturers manufacturer))
    )
)

;; Core Equipment NFT Functions

(define-public (mint-equipment
    (recipient principal)
    (equipment-type (string-ascii 50))
    (model (string-ascii 100))
    (serial-number (string-ascii 100))
    (manufacture-date uint)
    (certification-level (string-ascii 20))
)
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        (asserts! (is-authorized-manufacturer tx-sender) err-invalid-manufacturer)
        (try! (nft-mint? sport-proof-nft token-id recipient))
        (map-set equipment-metadata token-id {
            equipment-type: equipment-type,
            manufacturer: tx-sender,
            model: model,
            serial-number: serial-number,
            manufacture-date: manufacture-date,
            certification-level: certification-level
        })
        (map-set performance-data token-id {
            last-verified: stacks-block-height,
            usage-hours: u0,
            performance-score: u100,
            maintenance-records: u0
        })
        (map-set token-transfer-count token-id u0)
        (var-set last-token-id token-id)
        (ok token-id)
    )
)

(define-public (update-performance-data
    (token-id uint)
    (usage-hours uint)
    (performance-score uint)
)
    (let
        (
            (metadata (unwrap! (map-get? equipment-metadata token-id) err-token-not-found))
            (current-data (unwrap! (map-get? performance-data token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender (get manufacturer metadata)) err-not-authorized)
        (ok (map-set performance-data token-id {
            last-verified: stacks-block-height,
            usage-hours: usage-hours,
            performance-score: performance-score,
            maintenance-records: (+ (get maintenance-records current-data) u1)
        }))
    )
)

(define-public (burn (token-id uint))
    (let
        (
            (owner (unwrap! (nft-get-owner? sport-proof-nft token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-token-owner)
        (nft-burn? sport-proof-nft token-id owner)
    )
)

;; Read-Only Functions

(define-read-only (get-equipment-metadata (token-id uint))
    (ok (map-get? equipment-metadata token-id))
)

(define-read-only (get-performance-data (token-id uint))
    (ok (map-get? performance-data token-id))
)

(define-read-only (is-authorized-manufacturer (manufacturer principal))
    (or
        (is-eq manufacturer contract-owner)
        (default-to false (map-get? authorized-manufacturers manufacturer))
    )
)

(define-read-only (get-transfer-count (token-id uint))
    (ok (default-to u0 (map-get? token-transfer-count token-id)))
)

(define-read-only (get-transfer-record (token-id uint) (transfer-index uint))
    (ok (map-get? transfer-history {token-id: token-id, transfer-index: transfer-index}))
)

(define-read-only (get-equipment-authenticity (token-id uint))
    (let
        (
            (metadata (map-get? equipment-metadata token-id))
            (perf-data (map-get? performance-data token-id))
        )
        (ok {
            exists: (is-some metadata),
            metadata: metadata,
            performance: perf-data,
            verified: (is-some metadata)
        })
    )
)

;; Private Functions

;; Helper function to convert uint to ascii (simplified version)
(define-private (uint-to-ascii (value uint))
    (if (<= value u9)
        (unwrap-panic (element-at "0123456789" value))
        "0"
    )
)
