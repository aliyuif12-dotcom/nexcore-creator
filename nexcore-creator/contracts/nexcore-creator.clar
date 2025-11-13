;; NexCore Creator - Decentralized Patronage Ecosystem
;; A platform for creators to monetize work through dynamic value-sharing and temporal revenue streams

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-contract-expired (err u106))
(define-constant err-contract-active (err u107))
(define-constant err-invalid-duration (err u108))
(define-constant err-invalid-milestone (err u109))
(define-constant err-milestone-incomplete (err u110))
(define-constant err-already-verified (err u111))
(define-constant err-invalid-royalty (err u112))
(define-constant err-content-exists (err u113))
(define-constant err-not-patron (err u114))

;; Patronage tier constants
(define-constant tier-bronze u1)
(define-constant tier-silver u2)
(define-constant tier-gold u3)
(define-constant tier-platinum u4)

;; Content status constants
(define-constant status-pending u0)
(define-constant status-verified u1)
(define-constant status-disputed u2)

;; Data Variables
(define-data-var creator-nonce uint u0)
(define-data-var content-nonce uint u0)
(define-data-var patronage-contract-nonce uint u0)
(define-data-var dao-nonce uint u0)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee
(define-data-var emergency-fund-balance uint u0)

;; Data Maps

;; Creator profiles
(define-map creators
    { creator-id: uint }
    {
        creator-address: principal,
        name: (string-ascii 100),
        bio: (string-utf8 500),
        reputation-score: uint,
        total-patrons: uint,
        total-revenue: uint,
        created-at: uint,
        is-active: bool
    }
)

;; Creator address to ID mapping
(define-map creator-address-to-id
    { creator-address: principal }
    { creator-id: uint }
)

;; Creative works / content
(define-map content
    { content-id: uint }
    {
        creator-id: uint,
        title: (string-ascii 200),
        content-hash: (buff 32),
        fingerprint: (buff 32),
        status: uint,
        royalty-percentage: uint,
        total-earnings: uint,
        derivative-count: uint,
        created-at: uint,
        verified-at: (optional uint)
    }
)

;; Temporal patronage contracts
(define-map patronage-contracts
    { contract-id: uint }
    {
        patron: principal,
        creator-id: uint,
        tier: uint,
        amount-per-period: uint,
        start-block: uint,
        duration-blocks: uint,
        total-paid: uint,
        last-payment-block: uint,
        is-active: bool,
        performance-multiplier: uint ;; Basis points (10000 = 1x)
    }
)

;; Patronage Equity Tokens (PET)
(define-map patronage-equity
    { patron: principal, creator-id: uint }
    {
        tokens: uint,
        initial-investment: uint,
        current-value: uint,
        acquired-at: uint
    }
)

;; Content verification records
(define-map content-verifications
    { content-id: uint, verifier: principal }
    {
        verified: bool,
        verification-score: uint,
        verified-at: uint
    }
)

;; Derivative works tracking
(define-map derivative-works
    { derivative-id: uint }
    {
        original-content-id: uint,
        derivative-content-id: uint,
        royalty-split-percentage: uint,
        total-distributed: uint
    }
)

;; Creator milestones
(define-map milestones
    { creator-id: uint, milestone-id: uint }
    {
        description: (string-utf8 300),
        target-metric: uint,
        current-metric: uint,
        reward-amount: uint,
        is-completed: bool,
        completed-at: (optional uint)
    }
)

;; Creator DAOs
(define-map creator-daos
    { dao-id: uint }
    {
        creator-id: uint,
        dao-name: (string-ascii 100),
        total-members: uint,
        governance-token-supply: uint,
        treasury-balance: uint,
        created-at: uint
    }
)

;; Emergency fund contributions
(define-map emergency-fund-contributions
    { contributor: principal }
    {
        total-contributed: uint,
        last-contribution-at: uint
    }
)

;; Read-only functions

;; Get creator details
(define-read-only (get-creator (creator-id uint))
    (map-get? creators { creator-id: creator-id })
)

;; Get creator ID by address
(define-read-only (get-creator-id-by-address (creator-address principal))
    (map-get? creator-address-to-id { creator-address: creator-address })
)

;; Get content details
(define-read-only (get-content (content-id uint))
    (map-get? content { content-id: content-id })
)

;; Get patronage contract
(define-read-only (get-patronage-contract (contract-id uint))
    (map-get? patronage-contracts { contract-id: contract-id })
)

;; Get patronage equity
(define-read-only (get-patronage-equity (patron principal) (creator-id uint))
    (map-get? patronage-equity { patron: patron, creator-id: creator-id })
)

;; Get content verification
(define-read-only (get-content-verification (content-id uint) (verifier principal))
    (map-get? content-verifications { content-id: content-id, verifier: verifier })
)

;; Get derivative work
(define-read-only (get-derivative-work (derivative-id uint))
    (map-get? derivative-works { derivative-id: derivative-id })
)

;; Get milestone
(define-read-only (get-milestone (creator-id uint) (milestone-id uint))
    (map-get? milestones { creator-id: creator-id, milestone-id: milestone-id })
)

;; Get creator DAO
(define-read-only (get-creator-dao (dao-id uint))
    (map-get? creator-daos { dao-id: dao-id })
)

;; Calculate patronage equity value based on creator growth
(define-read-only (calculate-equity-value (initial-investment uint) (initial-reputation uint) (current-reputation uint))
    (if (is-eq initial-reputation u0)
        (ok initial-investment)
        (let
            (
                (growth-factor (/ (* current-reputation u10000) initial-reputation))
                (new-value (/ (* initial-investment growth-factor) u10000))
            )
            (ok new-value)
        )
    )
)

;; Calculate tier pricing
(define-read-only (get-tier-price (tier uint) (base-price uint))
    (if (is-eq tier tier-bronze)
        (ok base-price)
        (if (is-eq tier tier-silver)
            (ok (* base-price u2))
            (if (is-eq tier tier-gold)
                (ok (* base-price u4))
                (if (is-eq tier tier-platinum)
                    (ok (* base-price u8))
                    (err err-not-found)
                )
            )
        )
    )
)

;; Public functions

;; Register as creator
(define-public (register-creator (name (string-ascii 100)) (bio (string-utf8 500)))
    (let
        (
            (creator-id (+ (var-get creator-nonce) u1))
            (existing-creator (get-creator-id-by-address tx-sender))
        )
        (asserts! (is-none existing-creator) err-already-exists)

        (map-set creators
            { creator-id: creator-id }
            {
                creator-address: tx-sender,
                name: name,
                bio: bio,
                reputation-score: u100,
                total-patrons: u0,
                total-revenue: u0,
                created-at: block-height,
                is-active: true
            }
        )

        (map-set creator-address-to-id
            { creator-address: tx-sender }
            { creator-id: creator-id }
        )

        (var-set creator-nonce creator-id)
        (ok creator-id)
    )
)

;; Register creative work with proof of ownership
(define-public (register-content
    (creator-id uint)
    (title (string-ascii 200))
    (content-hash (buff 32))
    (fingerprint (buff 32))
    (royalty-percentage uint)
)
    (let
        (
            (creator (unwrap! (get-creator creator-id) err-not-found))
            (content-id (+ (var-get content-nonce) u1))
        )
        (asserts! (is-eq (get creator-address creator) tx-sender) err-unauthorized)
        (asserts! (<= royalty-percentage u100) err-invalid-royalty)

        (map-set content
            { content-id: content-id }
            {
                creator-id: creator-id,
                title: title,
                content-hash: content-hash,
                fingerprint: fingerprint,
                status: status-pending,
                royalty-percentage: royalty-percentage,
                total-earnings: u0,
                derivative-count: u0,
                created-at: block-height,
                verified-at: none
            }
        )

        (var-set content-nonce content-id)
        (ok content-id)
    )
)

;; Create temporal patronage contract
(define-public (create-patronage-contract
    (creator-id uint)
    (tier uint)
    (amount-per-period uint)
    (duration-blocks uint)
)
    (let
        (
            (creator (unwrap! (get-creator creator-id) err-not-found))
            (contract-id (+ (var-get patronage-contract-nonce) u1))
        )
        (asserts! (> amount-per-period u0) err-invalid-amount)
        (asserts! (> duration-blocks u0) err-invalid-duration)
        (asserts! (<= tier tier-platinum) err-not-found)

        ;; Transfer initial payment
        (try! (stx-transfer? amount-per-period tx-sender (as-contract tx-sender)))

        (map-set patronage-contracts
            { contract-id: contract-id }
            {
                patron: tx-sender,
                creator-id: creator-id,
                tier: tier,
                amount-per-period: amount-per-period,
                start-block: block-height,
                duration-blocks: duration-blocks,
                total-paid: amount-per-period,
                last-payment-block: block-height,
                is-active: true,
                performance-multiplier: u10000
            }
        )

        ;; Update creator stats
        (map-set creators
            { creator-id: creator-id }
            (merge creator { total-patrons: (+ (get total-patrons creator) u1) })
        )

        ;; Issue Patronage Equity Tokens
        (try! (issue-patronage-equity creator-id amount-per-period))

        (var-set patronage-contract-nonce contract-id)
        (ok contract-id)
    )
)

;; Issue Patronage Equity Tokens to patron
(define-private (issue-patronage-equity (creator-id uint) (investment-amount uint))
    (let
        (
            (creator (unwrap! (get-creator creator-id) err-not-found))
            (current-equity (default-to
                { tokens: u0, initial-investment: u0, current-value: u0, acquired-at: u0 }
                (get-patronage-equity tx-sender creator-id)
            ))
            (new-tokens (/ (* investment-amount u1000) u1)) ;; 1000 PET per STX
        )
        (map-set patronage-equity
            { patron: tx-sender, creator-id: creator-id }
            {
                tokens: (+ (get tokens current-equity) new-tokens),
                initial-investment: (+ (get initial-investment current-equity) investment-amount),
                current-value: (+ (get current-value current-equity) investment-amount),
                acquired-at: block-height
            }
        )
        (ok true)
    )
)

;; Process patronage payment
(define-public (process-patronage-payment (contract-id uint))
    (let
        (
            (contract (unwrap! (get-patronage-contract contract-id) err-not-found))
            (creator (unwrap! (get-creator (get creator-id contract)) err-not-found))
            (blocks-elapsed (- block-height (get last-payment-block contract)))
            (contract-end (+ (get start-block contract) (get duration-blocks contract)))
        )
        (asserts! (get is-active contract) err-contract-expired)
        (asserts! (is-eq (get patron contract) tx-sender) err-unauthorized)
        (asserts! (< block-height contract-end) err-contract-expired)

        (let
            (
                (payment-amount (get amount-per-period contract))
                (platform-fee (/ (* payment-amount (var-get platform-fee-percentage)) u100))
                (creator-payment (- payment-amount platform-fee))
            )
            ;; Transfer payment
            (try! (stx-transfer? payment-amount tx-sender (as-contract tx-sender)))
            (try! (as-contract (stx-transfer? creator-payment tx-sender (get creator-address creator))))

            ;; Update contract
            (map-set patronage-contracts
                { contract-id: contract-id }
                (merge contract {
                    total-paid: (+ (get total-paid contract) payment-amount),
                    last-payment-block: block-height
                })
            )

            ;; Update creator revenue
            (map-set creators
                { creator-id: (get creator-id contract) }
                (merge creator { total-revenue: (+ (get total-revenue creator) creator-payment) })
            )

            (ok payment-amount)
        )
    )
)

;; Verify content (community validation)
(define-public (verify-content (content-id uint) (verification-score uint))
    (let
        (
            (content-data (unwrap! (get-content content-id) err-not-found))
            (existing-verification (get-content-verification content-id tx-sender))
        )
        (asserts! (is-none existing-verification) err-already-verified)
        (asserts! (<= verification-score u100) err-invalid-amount)

        (map-set content-verifications
            { content-id: content-id, verifier: tx-sender }
            {
                verified: (>= verification-score u70),
                verification-score: verification-score,
                verified-at: block-height
            }
        )

        ;; Update content status if score is high enough
        (if (>= verification-score u80)
            (map-set content
                { content-id: content-id }
                (merge content-data {
                    status: status-verified,
                    verified-at: (some block-height)
                })
            )
            true
        )

        (ok true)
    )
)

;; Register derivative work with royalty split
(define-public (register-derivative
    (original-content-id uint)
    (derivative-title (string-ascii 200))
    (derivative-hash (buff 32))
    (derivative-fingerprint (buff 32))
    (royalty-split-percentage uint)
)
    (let
        (
            (original-content (unwrap! (get-content original-content-id) err-not-found))
            (creator-lookup (unwrap! (get-creator-id-by-address tx-sender) err-not-found))
            (derivative-creator-id (get creator-id creator-lookup))
            (derivative-content-id (+ (var-get content-nonce) u1))
        )
        (asserts! (<= royalty-split-percentage u50) err-invalid-royalty)

        ;; Register derivative content
        (try! (register-content
            derivative-creator-id
            derivative-title
            derivative-hash
            derivative-fingerprint
            (get royalty-percentage original-content)
        ))

        ;; Track derivative relationship
        (map-set derivative-works
            { derivative-id: derivative-content-id }
            {
                original-content-id: original-content-id,
                derivative-content-id: derivative-content-id,
                royalty-split-percentage: royalty-split-percentage,
                total-distributed: u0
            }
        )

        ;; Update original content derivative count
        (map-set content
            { content-id: original-content-id }
            (merge original-content {
                derivative-count: (+ (get derivative-count original-content) u1)
            })
        )

        (ok derivative-content-id)
    )
)

;; Update creator reputation based on performance
(define-public (update-creator-reputation (creator-id uint) (new-score uint))
    (let
        (
            (creator (unwrap! (get-creator creator-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-score u1000) err-invalid-amount)

        (map-set creators
            { creator-id: creator-id }
            (merge creator { reputation-score: new-score })
        )

        (ok true)
    )
)

;; Create milestone for creator
(define-public (create-milestone
    (creator-id uint)
    (milestone-id uint)
    (description (string-utf8 300))
    (target-metric uint)
    (reward-amount uint)
)
    (let
        (
            (creator (unwrap! (get-creator creator-id) err-not-found))
        )
        (asserts! (is-eq (get creator-address creator) tx-sender) err-unauthorized)

        (map-set milestones
            { creator-id: creator-id, milestone-id: milestone-id }
            {
                description: description,
                target-metric: target-metric,
                current-metric: u0,
                reward-amount: reward-amount,
                is-completed: false,
                completed-at: none
            }
        )

        (ok true)
    )
)

;; Complete milestone and release reward
(define-public (complete-milestone (creator-id uint) (milestone-id uint))
    (let
        (
            (milestone (unwrap! (get-milestone creator-id milestone-id) err-not-found))
            (creator (unwrap! (get-creator creator-id) err-not-found))
        )
        (asserts! (is-eq (get creator-address creator) tx-sender) err-unauthorized)
        (asserts! (>= (get current-metric milestone) (get target-metric milestone)) err-milestone-incomplete)
        (asserts! (not (get is-completed milestone)) err-already-verified)

        ;; Release reward from contract
        (try! (as-contract (stx-transfer? (get reward-amount milestone) tx-sender (get creator-address creator))))

        (map-set milestones
            { creator-id: creator-id, milestone-id: milestone-id }
            (merge milestone {
                is-completed: true,
                completed-at: (some block-height)
            })
        )

        (ok true)
    )
)

;; Contribute to emergency creator fund
(define-public (contribute-to-emergency-fund (amount uint))
    (let
        (
            (current-contribution (default-to
                { total-contributed: u0, last-contribution-at: u0 }
                (map-get? emergency-fund-contributions { contributor: tx-sender })
            ))
        )
        (asserts! (> amount u0) err-invalid-amount)

        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

        (map-set emergency-fund-contributions
            { contributor: tx-sender }
            {
                total-contributed: (+ (get total-contributed current-contribution) amount),
                last-contribution-at: block-height
            }
        )

        (var-set emergency-fund-balance (+ (var-get emergency-fund-balance) amount))
        (ok true)
    )
)

;; Request emergency fund assistance
(define-public (request-emergency-assistance (creator-id uint) (amount uint))
    (let
        (
            (creator (unwrap! (get-creator creator-id) err-not-found))
        )
        (asserts! (is-eq (get creator-address creator) tx-sender) err-unauthorized)
        (asserts! (<= amount (var-get emergency-fund-balance)) err-insufficient-funds)
        (asserts! (>= (get reputation-score creator) u500) err-unauthorized)

        (try! (as-contract (stx-transfer? amount tx-sender (get creator-address creator))))
        (var-set emergency-fund-balance (- (var-get emergency-fund-balance) amount))

        (ok true)
    )
)

;; Cancel patronage contract
(define-public (cancel-patronage-contract (contract-id uint))
    (let
        (
            (contract (unwrap! (get-patronage-contract contract-id) err-not-found))
        )
        (asserts! (is-eq (get patron contract) tx-sender) err-unauthorized)
        (asserts! (get is-active contract) err-contract-expired)

        (map-set patronage-contracts
            { contract-id: contract-id }
            (merge contract { is-active: false })
        )

        (ok true)
    )
)

;; Update platform fee (admin only)
(define-public (update-platform-fee (new-fee-percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee-percentage u20) err-invalid-amount)
        (var-set platform-fee-percentage new-fee-percentage)
        (ok true)
    )
)