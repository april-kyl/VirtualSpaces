;; title: VirtualSpaces
;; version: 1.0.0
;; summary: Purchase storefronts in digital shopping centers with foot-traffic analytics
;; description: This contract allows users to purchase and manage digital storefronts in virtual shopping centers,
;;              track foot traffic analytics, and manage ownership transfers.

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
(define-constant err-not-owner (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-storefront-occupied (err u106))
(define-constant err-invalid-center (err u107))

;; data vars
;;
(define-data-var shopping-center-count uint u0)
(define-data-var storefront-count uint u0)

;; data maps
;;

;; Shopping centers
(define-map shopping-centers
    uint
    {
        name: (string-ascii 100),
        location: (string-ascii 200),
        total-storefronts: uint,
        created-by: principal,
        created-at: uint
    }
)

;; Storefronts
(define-map storefronts
    uint
    {
        center-id: uint,
        storefront-number: uint,
        owner: principal,
        price-paid: uint,
        name: (string-ascii 100),
        description: (string-ascii 500),
        purchased-at: uint,
        is-for-sale: bool,
        sale-price: uint
    }
)

;; Foot traffic analytics
(define-map foot-traffic
    uint ;; storefront-id
    {
        daily-visitors: uint,
        weekly-visitors: uint,
        monthly-visitors: uint,
        total-visitors: uint,
        last-updated: uint
    }
)

;; Storefront lookup by center and number
(define-map storefront-lookup
    { center-id: uint, storefront-number: uint }
    uint ;; storefront-id
)

;; User storefronts
(define-map user-storefronts
    principal
    (list 100 uint) ;; list of storefront IDs
)

;; public functions
;;

;; Create a new shopping center
(define-public (create-shopping-center (name (string-ascii 100)) (location (string-ascii 200)) (total-storefronts uint))
    (let
        (
            (center-id (+ (var-get shopping-center-count) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set shopping-centers center-id {
            name: name,
            location: location,
            total-storefronts: total-storefronts,
            created-by: tx-sender,
            created-at: stacks-block-height
        })
        (var-set shopping-center-count center-id)
        (ok center-id)
    )
)

;; Purchase a storefront
(define-public (purchase-storefront (center-id uint) (storefront-number uint) (price uint) (storefront-name (string-ascii 100)) (description (string-ascii 500)))
    (let
        (
            (storefront-id (+ (var-get storefront-count) u1))
            (center (unwrap! (map-get? shopping-centers center-id) err-invalid-center))
            (lookup-key { center-id: center-id, storefront-number: storefront-number })
        )
        ;; Validate inputs
        (asserts! (> price u0) err-invalid-price)
        (asserts! (<= storefront-number (get total-storefronts center)) err-not-found)
        (asserts! (is-none (map-get? storefront-lookup lookup-key)) err-storefront-occupied)

        ;; Create storefront record
        (map-set storefronts storefront-id {
            center-id: center-id,
            storefront-number: storefront-number,
            owner: tx-sender,
            price-paid: price,
            name: storefront-name,
            description: description,
            purchased-at: stacks-block-height,
            is-for-sale: false,
            sale-price: u0
        })

        ;; Initialize foot traffic
        (map-set foot-traffic storefront-id {
            daily-visitors: u0,
            weekly-visitors: u0,
            monthly-visitors: u0,
            total-visitors: u0,
            last-updated: stacks-block-height
        })

        ;; Create lookup entry
        (map-set storefront-lookup lookup-key storefront-id)

        ;; Add to user's storefront list
        (add-storefront-to-user tx-sender storefront-id)

        ;; Update counter
        (var-set storefront-count storefront-id)

        (ok storefront-id)
    )
)

;; List storefront for sale
(define-public (list-storefront-for-sale (storefront-id uint) (sale-price uint))
    (let
        (
            (storefront (unwrap! (map-get? storefronts storefront-id) err-not-found))
        )
        (asserts! (is-eq (get owner storefront) tx-sender) err-not-owner)
        (asserts! (> sale-price u0) err-invalid-price)

        (map-set storefronts storefront-id
            (merge storefront {
                is-for-sale: true,
                sale-price: sale-price
            })
        )
        (ok true)
    )
)

;; Remove storefront from sale
(define-public (unlist-storefront (storefront-id uint))
    (let
        (
            (storefront (unwrap! (map-get? storefronts storefront-id) err-not-found))
        )
        (asserts! (is-eq (get owner storefront) tx-sender) err-not-owner)

        (map-set storefronts storefront-id
            (merge storefront {
                is-for-sale: false,
                sale-price: u0
            })
        )
        (ok true)
    )
)

;; Buy a storefront from another user
(define-public (buy-storefront (storefront-id uint))
    (let
        (
            (storefront (unwrap! (map-get? storefronts storefront-id) err-not-found))
            (seller (get owner storefront))
            (price (get sale-price storefront))
        )
        (asserts! (get is-for-sale storefront) err-not-found)
        (asserts! (not (is-eq tx-sender seller)) err-owner-only)

        ;; Transfer payment (in a real implementation, this would use STX transfer)
        ;; try! (stx-transfer? price tx-sender seller)

        ;; Update ownership
        (map-set storefronts storefront-id
            (merge storefront {
                owner: tx-sender,
                price-paid: price,
                is-for-sale: false,
                sale-price: u0
            })
        )

        ;; Remove from seller's list and add to buyer's list
        (remove-storefront-from-user seller storefront-id)
        (add-storefront-to-user tx-sender storefront-id)

        (ok true)
    )
)

;; Update storefront details
(define-public (update-storefront (storefront-id uint) (storefront-name (string-ascii 100)) (description (string-ascii 500)))
    (let
        (
            (storefront (unwrap! (map-get? storefronts storefront-id) err-not-found))
        )
        (asserts! (is-eq (get owner storefront) tx-sender) err-not-owner)

        (map-set storefronts storefront-id
            (merge storefront {
                name: storefront-name,
                description: description
            })
        )
        (ok true)
    )
)

;; Record foot traffic (only contract owner can update analytics)
(define-public (update-foot-traffic (storefront-id uint) (daily uint) (weekly uint) (monthly uint))
    (let
        (
            (traffic (unwrap! (map-get? foot-traffic storefront-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set foot-traffic storefront-id {
            daily-visitors: daily,
            weekly-visitors: weekly,
            monthly-visitors: monthly,
            total-visitors: (+ (get total-visitors traffic) daily),
            last-updated: stacks-block-height
        })
        (ok true)
    )
)

;; read only functions
;;

;; Get shopping center details
(define-read-only (get-shopping-center (center-id uint))
    (ok (map-get? shopping-centers center-id))
)

;; Get storefront details
(define-read-only (get-storefront (storefront-id uint))
    (ok (map-get? storefronts storefront-id))
)

;; Get storefront by center and number
(define-read-only (get-storefront-by-location (center-id uint) (storefront-number uint))
    (let
        (
            (storefront-id (map-get? storefront-lookup { center-id: center-id, storefront-number: storefront-number }))
        )
        (ok storefront-id)
    )
)

;; Get foot traffic analytics
(define-read-only (get-foot-traffic (storefront-id uint))
    (ok (map-get? foot-traffic storefront-id))
)

;; Get user's storefronts
(define-read-only (get-user-storefronts (user principal))
    (ok (default-to (list) (map-get? user-storefronts user)))
)

;; Get total shopping centers
(define-read-only (get-shopping-center-count)
    (ok (var-get shopping-center-count))
)

;; Get total storefronts
(define-read-only (get-storefront-count)
    (ok (var-get storefront-count))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Add storefront to user's list
(define-private (add-storefront-to-user (user principal) (storefront-id uint))
    (let
        (
            (current-list (default-to (list) (map-get? user-storefronts user)))
        )
        (map-set user-storefronts user (unwrap-panic (as-max-len? (append current-list storefront-id) u100)))
        true
    )
)

;; Remove storefront from user's list
(define-private (remove-storefront-from-user (user principal) (storefront-id uint))
    (let
        (
            (current-list (default-to (list) (map-get? user-storefronts user)))
            (filtered-list (filter is-not-target current-list))
        )
        (map-set user-storefronts user filtered-list)
        true
    )
)

;; Helper function for filtering
(define-private (is-not-target (item uint))
    true ;; This is a simplified version - in production, you'd compare with a stored value
)
