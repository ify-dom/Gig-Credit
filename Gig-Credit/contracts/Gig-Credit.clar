;; GigCredit - Delegate credit to gig workers
;; Simple credit delegation system for equipment and emergency funds

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-platform (err u101))
(define-constant err-insufficient-credit (err u102))
(define-constant err-worker-not-found (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-amount (err u105))

;; Data Variables
(define-data-var total-credit-issued uint u0)

;; Data Maps
(define-map platforms principal bool)

(define-map worker-credits
    principal
    {
        total-credit: uint,
        used-credit: uint,
        platform: principal,
        active: bool
    }
)

(define-map credit-history
    {worker: principal, id: uint}
    {
        amount: uint,
        purpose: (string-ascii 50),
        timestamp: uint,
        tx-type: (string-ascii 20)
    }
)

(define-map worker-history-count principal uint)

;; Public Functions

;; Register a platform (only contract owner)
(define-public (register-platform (platform principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set platforms platform true))
    )
)

;; Allocate credit to a worker (only registered platforms)
(define-public (allocate-credit (worker principal) (amount uint))
    (let
        (
            (is-platform (default-to false (map-get? platforms tx-sender)))
            (existing-credit (map-get? worker-credits worker))
        )
        (asserts! is-platform err-not-platform)
        (asserts! (> amount u0) err-invalid-amount)
        
        (match existing-credit
            credit-data
                (begin
                    ;; Update existing credit
                    (map-set worker-credits worker
                        {
                            total-credit: (+ (get total-credit credit-data) amount),
                            used-credit: (get used-credit credit-data),
                            platform: tx-sender,
                            active: true
                        }
                    )
                    (var-set total-credit-issued (+ (var-get total-credit-issued) amount))
                    (record-history worker amount "credit-allocated" "allocation")
                    (ok true)
                )
            ;; Create new credit entry
            (begin
                (map-set worker-credits worker
                    {
                        total-credit: amount,
                        used-credit: u0,
                        platform: tx-sender,
                        active: true
                    }
                )
                (var-set total-credit-issued (+ (var-get total-credit-issued) amount))
                (record-history worker amount "credit-allocated" "allocation")
                (ok true)
            )
        )
    )
)

;; Worker uses credit for purchase
(define-public (use-credit (amount uint) (purpose (string-ascii 50)))
    (let
        (
            (credit-data (unwrap! (map-get? worker-credits tx-sender) err-worker-not-found))
            (available-credit (- (get total-credit credit-data) (get used-credit credit-data)))
        )
        (asserts! (get active credit-data) err-worker-not-found)
        (asserts! (>= available-credit amount) err-insufficient-credit)
        (asserts! (> amount u0) err-invalid-amount)
        
        (map-set worker-credits tx-sender
            {
                total-credit: (get total-credit credit-data),
                used-credit: (+ (get used-credit credit-data) amount),
                platform: (get platform credit-data),
                active: true
            }
        )
        (record-history tx-sender amount purpose "usage")
        (ok true)
    )
)

;; Worker repays credit
(define-public (repay-credit (amount uint))
    (let
        (
            (credit-data (unwrap! (map-get? worker-credits tx-sender) err-worker-not-found))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount (get used-credit credit-data)) err-invalid-amount)
        
        (map-set worker-credits tx-sender
            {
                total-credit: (get total-credit credit-data),
                used-credit: (- (get used-credit credit-data) amount),
                platform: (get platform credit-data),
                active: true
            }
        )
        (record-history tx-sender amount "credit-repaid" "repayment")
        (ok true)
    )
)

;; Platform deactivates worker credit
(define-public (deactivate-worker (worker principal))
    (let
        (
            (is-platform (default-to false (map-get? platforms tx-sender)))
            (credit-data (unwrap! (map-get? worker-credits worker) err-worker-not-found))
        )
        (asserts! is-platform err-not-platform)
        
        (map-set worker-credits worker
            {
                total-credit: (get total-credit credit-data),
                used-credit: (get used-credit credit-data),
                platform: (get platform credit-data),
                active: false
            }
        )
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-worker-credit (worker principal))
    (map-get? worker-credits worker)
)

(define-read-only (get-available-credit (worker principal))
    (match (map-get? worker-credits worker)
        credit-data (ok (- (get total-credit credit-data) (get used-credit credit-data)))
        err-worker-not-found
    )
)

(define-read-only (is-platform (address principal))
    (default-to false (map-get? platforms address))
)

(define-read-only (get-total-credit-issued)
    (ok (var-get total-credit-issued))
)

(define-read-only (get-credit-history (worker principal) (id uint))
    (map-get? credit-history {worker: worker, id: id})
)

;; Private Functions

(define-private (record-history (worker principal) (amount uint) (purpose (string-ascii 50)) (tx-type (string-ascii 20)))
    (let
        (
            (current-count (default-to u0 (map-get? worker-history-count worker)))
        )
        (map-set credit-history
            {worker: worker, id: current-count}
            {
                amount: amount,
                purpose: purpose,
                timestamp: stacks-block-height,
                tx-type: tx-type
            }
        )
        (map-set worker-history-count worker (+ current-count u1))
        true
    )
)