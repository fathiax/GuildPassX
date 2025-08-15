;; Gas-Optimized Cross-Chain NFT-based Gaming Guild Membership System

;; Constants
(define-constant GUILD_MASTER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u102))
(define-constant ERR_INVALID_INPUT (err u103))
(define-constant ERR_ALREADY_CLAIMED (err u104))
(define-constant ERR_INVALID_PRINCIPAL (err u105))
(define-constant ERR_INSUFFICIENT_FUNDS (err u106))

;; Data Variables
(define-data-var last-membership-id uint u0)
(define-data-var bridge-oracle principal tx-sender)

;; Data Maps
(define-map guild-memberships
  uint
  {
    member: principal,
    tier-id: uint,
    expiry-block: uint
  }
)

(define-map membership-tiers
  uint
  {
    tier-name: (string-ascii 50),
    membership-fee: uint,
    validity-period: uint
  }
)

(define-map cross-realm-claims
  {realm: (string-ascii 20), token-id: (string-ascii 66)}
  bool
)

;; NFT Definition
(define-non-fungible-token guild-badge uint)

;; Private Functions
(define-private (is-guild-master)
  (is-eq tx-sender GUILD_MASTER)
)

(define-private (validate-tier-creation (tier-name (string-ascii 50)) (membership-fee uint) (validity-period uint))
  (and (> (len tier-name) u0) (< (len tier-name) u51) (> membership-fee u0) (> validity-period u0))
)

(define-private (validate-tier-selection (tier-id uint))
  (is-some (map-get? membership-tiers tier-id))
)

(define-private (is-valid-member (member principal))
  (not (is-eq member (as-contract tx-sender)))
)

(define-private (get-current-block-height)
  ;; Use burn-block-height which is available in all Clarity versions
  ;; This represents the Bitcoin block height at which the Stacks block was mined
  burn-block-height
)

(define-private (forge-membership-badge (member principal) (tier-id uint) (expiry-block uint))
  (let
    ((membership-id (+ (var-get last-membership-id) u1)))
    (try! (nft-mint? guild-badge membership-id member))
    (map-set guild-memberships membership-id
      {member: member, tier-id: tier-id, expiry-block: expiry-block})
    (var-set last-membership-id membership-id)
    (ok membership-id)
  )
)

;; Public Functions
(define-public (establish-membership-tier (tier-name (string-ascii 50)) (membership-fee uint) (validity-period uint))
  (let
    ((tier-id (+ (var-get last-membership-id) u1)))
    (asserts! (is-guild-master) ERR_NOT_AUTHORIZED)
    (asserts! (validate-tier-creation tier-name membership-fee validity-period) ERR_INVALID_INPUT)
    (map-set membership-tiers tier-id {tier-name: tier-name, membership-fee: membership-fee, validity-period: validity-period})
    (var-set last-membership-id tier-id)
    (ok tier-id)
  )
)

(define-public (join-guild (tier-id uint))
  (let
    (
      (tier-info (unwrap! (map-get? membership-tiers tier-id) ERR_NOT_FOUND))
      (current-height (get-current-block-height))
      (expiry-block (+ current-height (get validity-period tier-info)))
    )
    (asserts! (validate-tier-selection tier-id) ERR_INVALID_INPUT)
    (try! (stx-transfer? (get membership-fee tier-info) tx-sender (as-contract tx-sender)))
    (forge-membership-badge tx-sender tier-id expiry-block)
  )
)

(define-public (bridge-realm-membership (tier-id uint) (realm (string-ascii 20)) (token-id (string-ascii 66)))
  (let
    (
      (tier-info (unwrap! (map-get? membership-tiers tier-id) ERR_NOT_FOUND))
      (current-height (get-current-block-height))
      (expiry-block (+ current-height (get validity-period tier-info)))
      (claim-key {realm: realm, token-id: token-id})
    )
    (asserts! (is-eq tx-sender (var-get bridge-oracle)) ERR_NOT_AUTHORIZED)
    (asserts! (validate-tier-selection tier-id) ERR_INVALID_INPUT)
    (asserts! (is-none (map-get? cross-realm-claims claim-key)) ERR_ALREADY_CLAIMED)
    (map-set cross-realm-claims claim-key true)
    (forge-membership-badge tx-sender tier-id expiry-block)
  )
)

(define-public (update-bridge-oracle (new-oracle principal))
  (begin
    (asserts! (is-guild-master) ERR_NOT_AUTHORIZED)
    (asserts! (is-valid-member new-oracle) ERR_INVALID_PRINCIPAL)
    (ok (var-set bridge-oracle new-oracle))
  )
)

(define-public (transfer-badge (badge-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_AUTHORIZED)
    (asserts! (is-some (nft-get-owner? guild-badge badge-id)) ERR_NOT_FOUND)
    (asserts! (is-valid-member recipient) ERR_INVALID_PRINCIPAL)
    (try! (nft-transfer? guild-badge badge-id sender recipient))
    (let ((membership (unwrap! (map-get? guild-memberships badge-id) ERR_NOT_FOUND)))
      (ok (map-set guild-memberships badge-id 
        (merge membership {member: recipient})))
    )
  )
)

;; New function for sponsoring memberships
(define-public (sponsor-membership (tier-id uint) (new-member principal))
  (let
    (
      (tier-info (unwrap! (map-get? membership-tiers tier-id) ERR_NOT_FOUND))
      (current-height (get-current-block-height))
      (expiry-block (+ current-height (get validity-period tier-info)))
    )
    (asserts! (validate-tier-selection tier-id) ERR_INVALID_INPUT)
    (asserts! (is-valid-member new-member) ERR_INVALID_PRINCIPAL)
    (asserts! (>= (stx-get-balance tx-sender) (get membership-fee tier-info)) ERR_INSUFFICIENT_FUNDS)
    (try! (stx-transfer? (get membership-fee tier-info) tx-sender (as-contract tx-sender)))
    (forge-membership-badge new-member tier-id expiry-block)
  )
)

;; Read-only Functions
(define-read-only (get-membership-info (membership-id uint))
  (map-get? guild-memberships membership-id)
)

(define-read-only (get-tier-details (tier-id uint))
  (map-get? membership-tiers tier-id)
)

(define-read-only (is-realm-token-claimed (realm (string-ascii 20)) (token-id (string-ascii 66)))
  (default-to false (map-get? cross-realm-claims {realm: realm, token-id: token-id}))
)

(define-read-only (get-badge-owner (badge-id uint))
  (ok (nft-get-owner? guild-badge badge-id))
)

(define-read-only (get-latest-membership-id)
  (ok (var-get last-membership-id))
)

(define-read-only (get-current-height)
  (ok (get-current-block-height))
)

(define-read-only (is-membership-active (membership-id uint))
  (match (map-get? guild-memberships membership-id)
    membership-info (ok (> (get expiry-block membership-info) (get-current-block-height)))
    (err ERR_NOT_FOUND)
  )
)

(define-read-only (get-badge-metadata (badge-id uint))
  (ok (some "https://example.com/guild-badge"))
)