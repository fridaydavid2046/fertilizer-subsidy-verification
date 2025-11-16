;; Tokenized Fertilizer Subsidy Claim Verification System
;; A blockchain-based platform for transparent government subsidy verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-program (err u102))
(define-constant err-program-inactive (err u103))
(define-constant err-farmer-not-registered (err u104))
(define-constant err-already-registered (err u105))
(define-constant err-invalid-claim (err u106))
(define-constant err-claim-not-found (err u107))
(define-constant err-claim-already-processed (err u108))
(define-constant err-insufficient-budget (err u109))
(define-constant err-exceeds-limit (err u110))
(define-constant err-invalid-amount (err u111))
(define-constant err-invalid-parameters (err u112))
(define-constant err-claim-not-approved (err u113))
(define-constant err-already-disbursed (err u114))

;; Status codes
(define-constant status-pending u1)
(define-constant status-approved u2)
(define-constant status-rejected u3)
(define-constant status-disbursed u4)

;; Data Variables
(define-data-var program-counter uint u0)
(define-data-var claim-counter uint u0)
(define-data-var farmer-counter uint u0)

;; Data Maps

;; Subsidy programs with budget and rules
(define-map programs
  uint
  {
    name: (string-ascii 100),
    budget: uint,
    remaining-budget: uint,
    per-farmer-limit: uint,
    start-block: uint,
    end-block: uint,
    is-active: bool,
    created-by: principal,
    fertilizer-type: (string-ascii 50)
  }
)

;; Registered farmers with farm details
(define-map farmers
  principal
  {
    farmer-id: uint,
    name: (string-ascii 100),
    land-size: uint,
    crop-type: (string-ascii 50),
    location: (string-ascii 100),
    registration-block: uint,
    is-verified: bool,
    total-claims: uint,
    total-approved-amount: uint
  }
)

;; Individual subsidy claims
(define-map claims
  uint
  {
    program-id: uint,
    farmer: principal,
    fertilizer-type: (string-ascii 50),
    quantity: uint,
    amount-requested: uint,
    amount-approved: uint,
    status: uint,
    submission-block: uint,
    verification-block: uint,
    verifier: (optional principal),
    rejection-reason: (optional (string-ascii 200)),
    documentation-hash: (string-ascii 64),
    disbursement-block: uint
  }
)

;; Authorized verifiers
(define-map verifiers principal bool)

;; Track farmer claims per program
(define-map farmer-program-claims
  { farmer: principal, program-id: uint }
  { total-amount: uint, claim-count: uint }
)

;; Program statistics
(define-map program-stats
  uint
  {
    total-claims: uint,
    approved-claims: uint,
    rejected-claims: uint,
    disbursed-claims: uint,
    total-disbursed-amount: uint
  }
)

;; Administrative Functions

(define-public (create-program 
    (name (string-ascii 100))
    (budget uint)
    (per-farmer-limit uint)
    (duration uint)
    (fertilizer-type (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> budget u0) err-invalid-parameters)
    (asserts! (> per-farmer-limit u0) err-invalid-parameters)
    (asserts! (> duration u0) err-invalid-parameters)
    
    (let ((program-id (+ (var-get program-counter) u1)))
      (map-set programs program-id {
        name: name,
        budget: budget,
        remaining-budget: budget,
        per-farmer-limit: per-farmer-limit,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height duration),
        is-active: true,
        created-by: tx-sender,
        fertilizer-type: fertilizer-type
      })
      (map-set program-stats program-id {
        total-claims: u0,
        approved-claims: u0,
        rejected-claims: u0,
        disbursed-claims: u0,
        total-disbursed-amount: u0
      })
      (var-set program-counter program-id)
      (ok program-id)
    )
  )
)

(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set verifiers verifier true))
  )
)

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete verifiers verifier))
  )
)

(define-public (pause-program (program-id uint))
  (let ((program (unwrap! (map-get? programs program-id) err-invalid-program)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set programs program-id (merge program { is-active: false })))
  )
)

(define-public (resume-program (program-id uint))
  (let ((program (unwrap! (map-get? programs program-id) err-invalid-program)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set programs program-id (merge program { is-active: true })))
  )
)

;; Farmer Functions

(define-public (register-farmer
    (name (string-ascii 100))
    (land-size uint)
    (crop-type (string-ascii 50))
    (location (string-ascii 100)))
  (begin
    (asserts! (is-none (map-get? farmers tx-sender)) err-already-registered)
    (asserts! (> land-size u0) err-invalid-parameters)
    
    (let ((farmer-id (+ (var-get farmer-counter) u1)))
      (map-set farmers tx-sender {
        farmer-id: farmer-id,
        name: name,
        land-size: land-size,
        crop-type: crop-type,
        location: location,
        registration-block: stacks-block-height,
        is-verified: true,
        total-claims: u0,
        total-approved-amount: u0
      })
      (var-set farmer-counter farmer-id)
      (ok farmer-id)
    )
  )
)

(define-public (submit-claim
    (program-id uint)
    (fertilizer-type (string-ascii 50))
    (quantity uint)
    (amount-requested uint)
    (documentation-hash (string-ascii 64)))
  (let (
    (program (unwrap! (map-get? programs program-id) err-invalid-program))
    (farmer (unwrap! (map-get? farmers tx-sender) err-farmer-not-registered))
    (claim-id (+ (var-get claim-counter) u1))
    (farmer-prog-key { farmer: tx-sender, program-id: program-id })
    (existing-claims (default-to { total-amount: u0, claim-count: u0 } 
                       (map-get? farmer-program-claims farmer-prog-key)))
  )
    (asserts! (get is-active program) err-program-inactive)
    (asserts! (>= stacks-block-height (get start-block program)) err-program-inactive)
    (asserts! (<= stacks-block-height (get end-block program)) err-program-inactive)
    (asserts! (> amount-requested u0) err-invalid-amount)
    (asserts! (> quantity u0) err-invalid-parameters)
    (asserts! (<= (+ (get total-amount existing-claims) amount-requested) 
                  (get per-farmer-limit program)) err-exceeds-limit)
    
    (map-set claims claim-id {
      program-id: program-id,
      farmer: tx-sender,
      fertilizer-type: fertilizer-type,
      quantity: quantity,
      amount-requested: amount-requested,
      amount-approved: u0,
      status: status-pending,
      submission-block: stacks-block-height,
      verification-block: u0,
      verifier: none,
      rejection-reason: none,
      documentation-hash: documentation-hash,
      disbursement-block: u0
    })
    
    (map-set farmer-program-claims farmer-prog-key {
      total-amount: (+ (get total-amount existing-claims) amount-requested),
      claim-count: (+ (get claim-count existing-claims) u1)
    })
    
    (let ((stats (unwrap! (map-get? program-stats program-id) err-invalid-program)))
      (map-set program-stats program-id 
        (merge stats { total-claims: (+ (get total-claims stats) u1) }))
    )
    
    (map-set farmers tx-sender
      (merge farmer { total-claims: (+ (get total-claims farmer) u1) }))
    
    (var-set claim-counter claim-id)
    (ok claim-id)
  )
)

;; Verification Functions

(define-public (approve-claim (claim-id uint) (approved-amount uint))
  (let (
    (claim (unwrap! (map-get? claims claim-id) err-claim-not-found))
    (program (unwrap! (map-get? programs (get program-id claim)) err-invalid-program))
    (farmer (unwrap! (map-get? farmers (get farmer claim)) err-farmer-not-registered))
  )
    (asserts! (default-to false (map-get? verifiers tx-sender)) err-not-authorized)
    (asserts! (is-eq (get status claim) status-pending) err-claim-already-processed)
    (asserts! (> approved-amount u0) err-invalid-amount)
    (asserts! (<= approved-amount (get amount-requested claim)) err-invalid-amount)
    (asserts! (<= approved-amount (get remaining-budget program)) err-insufficient-budget)
    
    (map-set claims claim-id (merge claim {
      amount-approved: approved-amount,
      status: status-approved,
      verification-block: stacks-block-height,
      verifier: (some tx-sender)
    }))
    
    (map-set programs (get program-id claim) 
      (merge program { 
        remaining-budget: (- (get remaining-budget program) approved-amount) 
      }))
    
    (map-set farmers (get farmer claim)
      (merge farmer { 
        total-approved-amount: (+ (get total-approved-amount farmer) approved-amount)
      }))
    
    (let ((stats (unwrap! (map-get? program-stats (get program-id claim)) err-invalid-program)))
      (map-set program-stats (get program-id claim)
        (merge stats { approved-claims: (+ (get approved-claims stats) u1) }))
    )
    
    (ok true)
  )
)

(define-public (reject-claim (claim-id uint) (reason (string-ascii 200)))
  (let ((claim (unwrap! (map-get? claims claim-id) err-claim-not-found)))
    (asserts! (default-to false (map-get? verifiers tx-sender)) err-not-authorized)
    (asserts! (is-eq (get status claim) status-pending) err-claim-already-processed)
    
    (map-set claims claim-id (merge claim {
      status: status-rejected,
      verification-block: stacks-block-height,
      verifier: (some tx-sender),
      rejection-reason: (some reason)
    }))
    
    (let ((stats (unwrap! (map-get? program-stats (get program-id claim)) err-invalid-program)))
      (map-set program-stats (get program-id claim)
        (merge stats { rejected-claims: (+ (get rejected-claims stats) u1) }))
    )
    
    (ok true)
  )
)

(define-public (mark-disbursed (claim-id uint))
  (let ((claim (unwrap! (map-get? claims claim-id) err-claim-not-found)))
    (asserts! (default-to false (map-get? verifiers tx-sender)) err-not-authorized)
    (asserts! (is-eq (get status claim) status-approved) err-claim-not-approved)
    (asserts! (is-eq (get disbursement-block claim) u0) err-already-disbursed)
    
    (map-set claims claim-id (merge claim {
      status: status-disbursed,
      disbursement-block: stacks-block-height
    }))
    
    (let ((stats (unwrap! (map-get? program-stats (get program-id claim)) err-invalid-program)))
      (map-set program-stats (get program-id claim)
        (merge stats { 
          disbursed-claims: (+ (get disbursed-claims stats) u1),
          total-disbursed-amount: (+ (get total-disbursed-amount stats) 
                                     (get amount-approved claim))
        }))
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-program (program-id uint))
  (map-get? programs program-id)
)

(define-read-only (get-farmer (farmer-address principal))
  (map-get? farmers farmer-address)
)

(define-read-only (get-claim (claim-id uint))
  (map-get? claims claim-id)
)

(define-read-only (is-verifier (address principal))
  (default-to false (map-get? verifiers address))
)

(define-read-only (get-program-stats (program-id uint))
  (map-get? program-stats program-id)
)

(define-read-only (get-farmer-program-claims (farmer principal) (program-id uint))
  (map-get? farmer-program-claims { farmer: farmer, program-id: program-id })
)

(define-read-only (get-program-counter)
  (var-get program-counter)
)

(define-read-only (get-claim-counter)
  (var-get claim-counter)
)

(define-read-only (get-farmer-counter)
  (var-get farmer-counter)
)

(define-read-only (check-program-active (program-id uint))
  (match (map-get? programs program-id)
    program (and (get is-active program)
                 (>= stacks-block-height (get start-block program))
                 (<= stacks-block-height (get end-block program)))
    false
  )
)

(define-read-only (get-claim-status-name (status uint))
  (if (is-eq status status-pending)
    "pending"
    (if (is-eq status status-approved)
      "approved"
      (if (is-eq status status-rejected)
        "rejected"
        (if (is-eq status status-disbursed)
          "disbursed"
          "unknown"
        )
      )
    )
  )
)

;; title: fertilizer-subsidy
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

