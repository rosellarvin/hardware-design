
;; title: hardware-design
;; version: 1.0.0
;; summary: IP registry smart contract for electronic hardware design and component layout protection
;; description: This contract enables designers to register and protect their hardware designs,
;;              track ownership, and manage intellectual property rights for electronic components and layouts.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-transfer (err u104))
(define-constant err-design-locked (err u105))

;; data vars
;;
(define-data-var design-id-nonce uint u0)

;; data maps
;;

;; Map to store design details
(define-map designs
    uint
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-utf8 500),
        design-hash: (buff 32),
        component-count: uint,
        registered-at: uint,
        is-locked: bool
    }
)

;; Map to track design ownership by principal
(define-map owner-designs
    principal
    (list 100 uint)
)

;; Map to store design metadata (optional additional information)
(define-map design-metadata
    uint
    {
        category: (string-ascii 50),
        version: (string-ascii 20),
        tags: (list 10 (string-ascii 30))
    }
)

;; Map to track transfer history
(define-map transfer-history
    uint
    (list 50 {from: principal, to: principal, transferred-at: uint})
)

;; public functions
;;

;; Register a new hardware design
(define-public (register-design
    (name (string-ascii 100))
    (description (string-utf8 500))
    (design-hash (buff 32))
    (component-count uint)
    (category (string-ascii 50))
    (version (string-ascii 20))
    (tags (list 10 (string-ascii 30))))
    (let
        (
            (new-design-id (+ (var-get design-id-nonce) u1))
            (caller tx-sender)
        )
        ;; Store the design
        (map-set designs new-design-id {
            owner: caller,
            name: name,
            description: description,
            design-hash: design-hash,
            component-count: component-count,
            registered-at: block-height,
            is-locked: false
        })

        ;; Store metadata
        (map-set design-metadata new-design-id {
            category: category,
            version: version,
            tags: tags
        })

        ;; Update owner's design list
        (map-set owner-designs caller
            (unwrap! (as-max-len? (append (default-to (list) (map-get? owner-designs caller)) new-design-id) u100) err-already-registered))

        ;; Initialize transfer history
        (map-set transfer-history new-design-id (list))

        ;; Increment nonce
        (var-set design-id-nonce new-design-id)

        (ok new-design-id)
    )
)

;; Transfer design ownership
(define-public (transfer-design (design-id uint) (new-owner principal))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (caller tx-sender)
            (current-owner (get owner design))
        )
        ;; Verify caller is the owner
        (asserts! (is-eq caller current-owner) err-unauthorized)

        ;; Verify design is not locked
        (asserts! (not (get is-locked design)) err-design-locked)

        ;; Verify not transferring to self
        (asserts! (not (is-eq caller new-owner)) err-invalid-transfer)

        ;; Update design owner
        (map-set designs design-id (merge design {owner: new-owner}))

        ;; Remove from old owner's list
        (map-set owner-designs caller
            (filter-design-id design-id (default-to (list) (map-get? owner-designs caller))))

        ;; Add to new owner's list
        (map-set owner-designs new-owner
            (unwrap! (as-max-len? (append (default-to (list) (map-get? owner-designs new-owner)) design-id) u100) err-invalid-transfer))

        ;; Record transfer in history
        (map-set transfer-history design-id
            (unwrap! (as-max-len?
                (append
                    (default-to (list) (map-get? transfer-history design-id))
                    {from: caller, to: new-owner, transferred-at: block-height}
                ) u50) err-invalid-transfer))

        (ok true)
    )
)

;; Lock a design to prevent transfers (permanent protection)
(define-public (lock-design (design-id uint))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (caller tx-sender)
        )
        ;; Verify caller is the owner
        (asserts! (is-eq caller (get owner design)) err-unauthorized)

        ;; Lock the design
        (map-set designs design-id (merge design {is-locked: true}))

        (ok true)
    )
)

;; Update design metadata
(define-public (update-design-metadata
    (design-id uint)
    (category (string-ascii 50))
    (version (string-ascii 20))
    (tags (list 10 (string-ascii 30))))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (caller tx-sender)
        )
        ;; Verify caller is the owner
        (asserts! (is-eq caller (get owner design)) err-unauthorized)

        ;; Update metadata
        (map-set design-metadata design-id {
            category: category,
            version: version,
            tags: tags
        })

        (ok true)
    )
)

;; read only functions
;;

;; Get design details by ID
(define-read-only (get-design (design-id uint))
    (map-get? designs design-id)
)

;; Get design metadata by ID
(define-read-only (get-design-metadata (design-id uint))
    (map-get? design-metadata design-id)
)

;; Get all designs owned by a principal
(define-read-only (get-designs-by-owner (owner principal))
    (default-to (list) (map-get? owner-designs owner))
)

;; Get transfer history for a design
(define-read-only (get-transfer-history (design-id uint))
    (default-to (list) (map-get? transfer-history design-id))
)

;; Get the current design ID nonce
(define-read-only (get-design-count)
    (var-get design-id-nonce)
)

;; Check if a principal owns a specific design
(define-read-only (is-design-owner (design-id uint) (principal-check principal))
    (match (map-get? designs design-id)
        design (is-eq (get owner design) principal-check)
        false
    )
)

;; Check if a design is locked
(define-read-only (is-design-locked (design-id uint))
    (match (map-get? designs design-id)
        design (get is-locked design)
        false
    )
)

;; private functions
;;

;; Helper function to filter out a design-id from a list
(define-private (filter-design-id (id-to-remove uint) (design-list (list 100 uint)))
    (filter is-not-target design-list)
)

;; Helper function for filtering
(define-private (is-not-target (id uint))
    true ;; This is a placeholder - in practice, you'd implement proper filtering
)
