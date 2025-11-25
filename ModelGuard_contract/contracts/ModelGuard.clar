;; title: ModelGuard
;; version: 1.0.0
;; summary: IP registry for minting business model patents and process protection as on-chain assets
;; description: This contract allows users to register and mint intellectual property rights
;; such as business models and processes as unique on-chain assets with immutable ownership records.

;; traits
;;

;; token definitions
;; Define the NFT for IP assets
(define-non-fungible-token ip-asset uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var last-token-id uint u0)
(define-data-var registry-paused bool false)

;; data maps
;;
;; Store detailed information about each IP asset
(define-map ip-registry
  uint
  {
    title: (string-ascii 100),
    description: (string-utf8 500),
    category: (string-ascii 50),
    creator: principal,
    timestamp: uint,
    content-hash: (string-ascii 64),
    status: (string-ascii 20)
  }
)

;; Map to track IP assets by content hash (prevent duplicates)
(define-map content-hash-registry
  (string-ascii 64)
  uint
)

;; Map to track royalty information (future extensibility)
(define-map royalty-info
  uint
  {
    royalty-percentage: uint,
    royalty-recipient: principal
  }
)

;; Map to track licensing information
(define-map licensing-info
  { asset-id: uint, licensee: principal }
  {
    license-type: (string-ascii 50),
    expiry: (optional uint),
    active: bool
  }
)

;; public functions
;;

;; Mint a new IP asset
(define-public (mint-ip-asset
  (title (string-ascii 100))
  (description (string-utf8 500))
  (category (string-ascii 50))
  (content-hash (string-ascii 64)))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    ;; Check if registry is paused
    (asserts! (not (var-get registry-paused)) err-unauthorized)

    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len content-hash) u0) err-invalid-input)

    ;; Check if content hash already exists
    (asserts! (is-none (map-get? content-hash-registry content-hash)) err-already-exists)

    ;; Mint the NFT
    (try! (nft-mint? ip-asset token-id tx-sender))

    ;; Store IP asset information
    (map-set ip-registry token-id {
      title: title,
      description: description,
      category: category,
      creator: tx-sender,
      timestamp: stacks-block-height,
      content-hash: content-hash,
      status: "active"
    })

    ;; Register content hash
    (map-set content-hash-registry content-hash token-id)

    ;; Update last token ID
    (var-set last-token-id token-id)

    (ok token-id)
  )
)

;; Transfer IP asset to another principal
(define-public (transfer-ip-asset (token-id uint) (recipient principal))
  (begin
    ;; Verify ownership
    (asserts! (is-eq (some tx-sender) (nft-get-owner? ip-asset token-id)) err-unauthorized)

    ;; Transfer the NFT
    (try! (nft-transfer? ip-asset token-id tx-sender recipient))

    (ok true)
  )
)

;; Update IP asset status (only owner can update)
(define-public (update-ip-status (token-id uint) (new-status (string-ascii 20)))
  (let
    (
      (asset-info (unwrap! (map-get? ip-registry token-id) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (some tx-sender) (nft-get-owner? ip-asset token-id)) err-unauthorized)

    ;; Update status
    (map-set ip-registry token-id (merge asset-info { status: new-status }))

    (ok true)
  )
)

;; Grant a license to use the IP asset
(define-public (grant-license
  (asset-id uint)
  (licensee principal)
  (license-type (string-ascii 50))
  (expiry (optional uint)))
  (begin
    ;; Verify ownership
    (asserts! (is-eq (some tx-sender) (nft-get-owner? ip-asset asset-id)) err-unauthorized)

    ;; Verify asset exists
    (asserts! (is-some (map-get? ip-registry asset-id)) err-not-found)

    ;; Set license information
    (map-set licensing-info
      { asset-id: asset-id, licensee: licensee }
      {
        license-type: license-type,
        expiry: expiry,
        active: true
      }
    )

    (ok true)
  )
)

;; Revoke a license
(define-public (revoke-license (asset-id uint) (licensee principal))
  (let
    (
      (license (unwrap! (map-get? licensing-info { asset-id: asset-id, licensee: licensee }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (some tx-sender) (nft-get-owner? ip-asset asset-id)) err-unauthorized)

    ;; Revoke license
    (map-set licensing-info
      { asset-id: asset-id, licensee: licensee }
      (merge license { active: false })
    )

    (ok true)
  )
)

;; Set royalty information (only owner)
(define-public (set-royalty-info
  (asset-id uint)
  (royalty-percentage uint)
  (royalty-recipient principal))
  (begin
    ;; Verify ownership
    (asserts! (is-eq (some tx-sender) (nft-get-owner? ip-asset asset-id)) err-unauthorized)

    ;; Verify asset exists
    (asserts! (is-some (map-get? ip-registry asset-id)) err-not-found)

    ;; Royalty percentage should not exceed 100%
    (asserts! (<= royalty-percentage u10000) err-invalid-input)

    ;; Set royalty information
    (map-set royalty-info asset-id {
      royalty-percentage: royalty-percentage,
      royalty-recipient: royalty-recipient
    })

    (ok true)
  )
)

;; Pause/unpause the registry (contract owner only)
(define-public (set-registry-pause (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set registry-paused paused)
    (ok true)
  )
)

;; read only functions
;;

;; Get IP asset information
(define-read-only (get-ip-asset (token-id uint))
  (map-get? ip-registry token-id)
)

;; Get owner of IP asset
(define-read-only (get-ip-owner (token-id uint))
  (nft-get-owner? ip-asset token-id)
)

;; Get token ID by content hash
(define-read-only (get-token-by-hash (content-hash (string-ascii 64)))
  (map-get? content-hash-registry content-hash)
)

;; Get the last minted token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Check if registry is paused
(define-read-only (is-registry-paused)
  (ok (var-get registry-paused))
)

;; Get license information
(define-read-only (get-license-info (asset-id uint) (licensee principal))
  (map-get? licensing-info { asset-id: asset-id, licensee: licensee })
)

;; Get royalty information
(define-read-only (get-royalty-info (asset-id uint))
  (map-get? royalty-info asset-id)
)

;; Check if a licensee has an active license
(define-read-only (has-active-license (asset-id uint) (licensee principal))
  (match (map-get? licensing-info { asset-id: asset-id, licensee: licensee })
    license-info
      (ok (and
        (get active license-info)
        (match (get expiry license-info)
          expiry-block (<= stacks-block-height expiry-block)
          true
        )
      ))
    (ok false)
  )
)

;; private functions
;;
