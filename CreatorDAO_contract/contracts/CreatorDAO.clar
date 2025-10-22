;; title: CreatorDAO
;; version: 1.0.0
;; summary: Creator monetization index tracking influencer platforms, content tools, and social commerce infrastructure
;; description: A decentralized platform for tracking and indexing creator economy metrics,
;;              including platform performance, content tool adoption, and social commerce revenue

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-value (err u104))

;; data vars
;;
(define-data-var total-platforms uint u0)
(define-data-var total-creators uint u0)
(define-data-var total-revenue uint u0)

;; data maps
;;

;; Platform registry - tracks influencer platforms and social commerce tools
(define-map platforms
    { platform-id: uint }
    {
        name: (string-ascii 100),
        platform-type: (string-ascii 50), ;; "social-media", "content-tool", "commerce"
        creator: principal,
        total-users: uint,
        revenue: uint,
        active: bool,
        created-at: uint
    }
)

;; Creator profiles - individual content creators using the platform
(define-map creators
    { creator-address: principal }
    {
        username: (string-ascii 50),
        platform-count: uint,
        total-followers: uint,
        total-earnings: uint,
        verified: bool,
        joined-at: uint
    }
)

;; Platform-Creator relationship - tracks which creators use which platforms
(define-map platform-creators
    { platform-id: uint, creator-address: principal }
    {
        follower-count: uint,
        engagement-rate: uint, ;; stored as basis points (100 = 1%)
        monthly-revenue: uint,
        joined-platform-at: uint,
        active: bool
    }
)

;; Content tools index - tracks adoption of creator tools
(define-map content-tools
    { tool-id: uint }
    {
        name: (string-ascii 100),
        category: (string-ascii 50), ;; "video-editing", "analytics", "monetization", etc.
        adoption-count: uint,
        average-rating: uint, ;; out of 100
        creator: principal,
        active: bool
    }
)

;; Revenue metrics - aggregated revenue data
(define-map revenue-metrics
    { metric-id: uint }
    {
        platform-id: uint,
        period: (string-ascii 20), ;; "2024-01", etc.
        total-revenue: uint,
        transaction-count: uint,
        average-transaction: uint,
        recorded-at: uint
    }
)

;; Platform administrator mapping
(define-map platform-admins
    { platform-id: uint, admin: principal }
    { authorized: bool }
)

;; public functions
;;

;; Register a new platform
(define-public (register-platform (name (string-ascii 100)) (platform-type (string-ascii 50)))
    (let
        (
            (new-platform-id (+ (var-get total-platforms) u1))
        )
        (asserts! (> (len name) u0) err-invalid-value)
        (map-set platforms
            { platform-id: new-platform-id }
            {
                name: name,
                platform-type: platform-type,
                creator: tx-sender,
                total-users: u0,
                revenue: u0,
                active: true,
                created-at: block-height
            }
        )
        (var-set total-platforms new-platform-id)
        (ok new-platform-id)
    )
)

;; Register as a creator
(define-public (register-creator (username (string-ascii 50)))
    (begin
        (asserts! (is-none (map-get? creators { creator-address: tx-sender })) err-already-exists)
        (asserts! (> (len username) u0) err-invalid-value)
        (map-set creators
            { creator-address: tx-sender }
            {
                username: username,
                platform-count: u0,
                total-followers: u0,
                total-earnings: u0,
                verified: false,
                joined-at: block-height
            }
        )
        (var-set total-creators (+ (var-get total-creators) u1))
        (ok true)
    )
)

;; Join a platform as a creator
(define-public (join-platform (platform-id uint) (follower-count uint) (engagement-rate uint))
    (let
        (
            (platform (unwrap! (map-get? platforms { platform-id: platform-id }) err-not-found))
            (creator (unwrap! (map-get? creators { creator-address: tx-sender }) err-not-found))
        )
        (asserts! (get active platform) err-invalid-value)
        (asserts! (is-none (map-get? platform-creators { platform-id: platform-id, creator-address: tx-sender })) err-already-exists)

        ;; Add creator to platform
        (map-set platform-creators
            { platform-id: platform-id, creator-address: tx-sender }
            {
                follower-count: follower-count,
                engagement-rate: engagement-rate,
                monthly-revenue: u0,
                joined-platform-at: block-height,
                active: true
            }
        )

        ;; Update creator stats
        (map-set creators
            { creator-address: tx-sender }
            (merge creator {
                platform-count: (+ (get platform-count creator) u1),
                total-followers: (+ (get total-followers creator) follower-count)
            })
        )

        ;; Update platform stats
        (map-set platforms
            { platform-id: platform-id }
            (merge platform { total-users: (+ (get total-users platform) u1) })
        )

        (ok true)
    )
)

;; Update creator revenue on a platform
(define-public (update-creator-revenue (platform-id uint) (creator-address principal) (revenue uint))
    (let
        (
            (platform (unwrap! (map-get? platforms { platform-id: platform-id }) err-not-found))
            (platform-creator (unwrap! (map-get? platform-creators { platform-id: platform-id, creator-address: creator-address }) err-not-found))
            (creator (unwrap! (map-get? creators { creator-address: creator-address }) err-not-found))
        )
        ;; Only platform creator or contract owner can update
        (asserts! (or (is-eq tx-sender (get creator platform)) (is-eq tx-sender contract-owner)) err-unauthorized)

        ;; Update platform-creator revenue
        (map-set platform-creators
            { platform-id: platform-id, creator-address: creator-address }
            (merge platform-creator { monthly-revenue: revenue })
        )

        ;; Update creator total earnings
        (map-set creators
            { creator-address: creator-address }
            (merge creator { total-earnings: (+ (get total-earnings creator) revenue) })
        )

        ;; Update platform revenue
        (map-set platforms
            { platform-id: platform-id }
            (merge platform { revenue: (+ (get revenue platform) revenue) })
        )

        ;; Update global revenue
        (var-set total-revenue (+ (var-get total-revenue) revenue))

        (ok true)
    )
)

;; Register a content tool
(define-public (register-content-tool (tool-id uint) (name (string-ascii 100)) (category (string-ascii 50)))
    (begin
        (asserts! (is-none (map-get? content-tools { tool-id: tool-id })) err-already-exists)
        (asserts! (> (len name) u0) err-invalid-value)
        (map-set content-tools
            { tool-id: tool-id }
            {
                name: name,
                category: category,
                adoption-count: u0,
                average-rating: u0,
                creator: tx-sender,
                active: true
            }
        )
        (ok true)
    )
)

;; Record revenue metrics for a platform
(define-public (record-revenue-metric
    (metric-id uint)
    (platform-id uint)
    (period (string-ascii 20))
    (revenue uint)
    (transaction-count uint))
    (let
        (
            (platform (unwrap! (map-get? platforms { platform-id: platform-id }) err-not-found))
            (average-tx (if (> transaction-count u0) (/ revenue transaction-count) u0))
        )
        (asserts! (or (is-eq tx-sender (get creator platform)) (is-eq tx-sender contract-owner)) err-unauthorized)
        (map-set revenue-metrics
            { metric-id: metric-id }
            {
                platform-id: platform-id,
                period: period,
                total-revenue: revenue,
                transaction-count: transaction-count,
                average-transaction: average-tx,
                recorded-at: block-height
            }
        )
        (ok true)
    )
)

;; Update content tool adoption
(define-public (update-tool-adoption (tool-id uint) (adoption-delta uint))
    (let
        (
            (tool (unwrap! (map-get? content-tools { tool-id: tool-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator tool)) err-unauthorized)
        (map-set content-tools
            { tool-id: tool-id }
            (merge tool { adoption-count: (+ (get adoption-count tool) adoption-delta) })
        )
        (ok true)
    )
)

;; Verify a creator (only contract owner)
(define-public (verify-creator (creator-address principal))
    (let
        (
            (creator (unwrap! (map-get? creators { creator-address: creator-address }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set creators
            { creator-address: creator-address }
            (merge creator { verified: true })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get platform details
(define-read-only (get-platform (platform-id uint))
    (ok (map-get? platforms { platform-id: platform-id }))
)

;; Get creator profile
(define-read-only (get-creator (creator-address principal))
    (ok (map-get? creators { creator-address: creator-address }))
)

;; Get platform-creator relationship
(define-read-only (get-platform-creator (platform-id uint) (creator-address principal))
    (ok (map-get? platform-creators { platform-id: platform-id, creator-address: creator-address }))
)

;; Get content tool
(define-read-only (get-content-tool (tool-id uint))
    (ok (map-get? content-tools { tool-id: tool-id }))
)

;; Get revenue metric
(define-read-only (get-revenue-metric (metric-id uint))
    (ok (map-get? revenue-metrics { metric-id: metric-id }))
)

;; Get total platforms count
(define-read-only (get-total-platforms)
    (ok (var-get total-platforms))
)

;; Get total creators count
(define-read-only (get-total-creators)
    (ok (var-get total-creators))
)

;; Get total revenue
(define-read-only (get-total-revenue)
    (ok (var-get total-revenue))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
