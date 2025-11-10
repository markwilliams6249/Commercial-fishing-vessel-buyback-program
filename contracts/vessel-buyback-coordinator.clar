;; Vessel Buyback Coordinator Smart Contract
;; Manages fishing vessel buyback program for fleet capacity reduction and sustainability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-processed (err u104))
(define-constant err-invalid-input (err u105))
(define-constant err-insufficient-funds (err u106))

;; Application Status Constants
(define-constant status-submitted u1)
(define-constant status-under-review u2)
(define-constant status-appraised u3)
(define-constant status-approved u4)
(define-constant status-retirement-initiated u5)
(define-constant status-retired u6)
(define-constant status-payment-processed u7)
(define-constant status-rejected u8)

;; Data Variables
(define-data-var application-counter uint u0)
(define-data-var appraisal-counter uint u0)
(define-data-var total-capacity-retired uint u0)
(define-data-var program-budget uint u0)

;; Data Maps

;; Program administrators
(define-map administrators principal bool)

;; Certified appraisers
(define-map appraisers principal bool)

;; Applications storage
(define-map applications
  uint
  {
    application-id: uint,
    vessel-name: (string-ascii 100),
    vessel-registration: (string-ascii 50),
    vessel-type: (string-ascii 50),
    vessel-length: uint,
    gross-tonnage: uint,
    owner: principal,
    submitted-at: uint,
    status: uint,
    eligibility-verified: bool
  }
)

;; Appraisals storage
(define-map appraisals
  uint
  {
    appraisal-id: uint,
    application-id: uint,
    appraiser: principal,
    appraised-value: uint,
    methodology: (string-ascii 200),
    appraisal-date: uint,
    market-conditions: (string-ascii 200)
  }
)

;; Approvals storage
(define-map approvals
  uint
  {
    application-id: uint,
    approved-by: principal,
    approval-date: uint,
    buyback-amount: uint,
    payment-schedule: (string-ascii 100),
    conditions: (string-ascii 300)
  }
)

;; Retirements storage
(define-map retirements
  uint
  {
    application-id: uint,
    retirement-date: uint,
    disposal-method: (string-ascii 100),
    verification-officer: principal,
    documentation: (string-ascii 200),
    capacity-reduction: uint
  }
)

;; Payments storage
(define-map payments
  uint
  {
    application-id: uint,
    amount-paid: uint,
    payment-date: uint,
    payment-method: (string-ascii 50),
    processed-by: principal,
    transaction-ref: (string-ascii 100)
  }
)

;; Application to appraisal mapping
(define-map application-appraisals uint uint)

;; Private Functions

(define-private (is-administrator (account principal))
  (default-to false (map-get? administrators account))
)

(define-private (is-appraiser (account principal))
  (default-to false (map-get? appraisers account))
)

(define-private (is-valid-status (status uint))
  (or 
    (is-eq status status-submitted)
    (is-eq status status-under-review)
    (is-eq status status-appraised)
    (is-eq status status-approved)
    (is-eq status status-retirement-initiated)
    (is-eq status status-retired)
    (is-eq status status-payment-processed)
    (is-eq status status-rejected)
  )
)

;; Public Functions - Administrative

(define-public (register-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set administrators admin true))
  )
)

(define-public (revoke-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set administrators admin false))
  )
)

(define-public (register-appraiser (appraiser principal))
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) (is-administrator tx-sender)) err-unauthorized)
    (ok (map-set appraisers appraiser true))
  )
)

(define-public (revoke-appraiser (appraiser principal))
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) (is-administrator tx-sender)) err-unauthorized)
    (ok (map-set appraisers appraiser false))
  )
)

(define-public (set-program-budget (budget uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set program-budget budget))
  )
)

;; Public Functions - Application Management

(define-public (submit-application
  (vessel-name (string-ascii 100))
  (vessel-registration (string-ascii 50))
  (vessel-type (string-ascii 50))
  (vessel-length uint)
  (gross-tonnage uint)
)
  (let
    (
      (application-id (+ (var-get application-counter) u1))
    )
    (asserts! (> (len vessel-name) u0) err-invalid-input)
    (asserts! (> (len vessel-registration) u0) err-invalid-input)
    (asserts! (> vessel-length u0) err-invalid-input)
    (asserts! (> gross-tonnage u0) err-invalid-input)
    
    (map-set applications application-id
      {
        application-id: application-id,
        vessel-name: vessel-name,
        vessel-registration: vessel-registration,
        vessel-type: vessel-type,
        vessel-length: vessel-length,
        gross-tonnage: gross-tonnage,
        owner: tx-sender,
        submitted-at: stacks-block-height,
        status: status-submitted,
        eligibility-verified: false
      }
    )
    (var-set application-counter application-id)
    (ok application-id)
  )
)

(define-public (verify-eligibility (application-id uint) (is-eligible bool))
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-not-found))
    )
    (asserts! (is-administrator tx-sender) err-unauthorized)
    (asserts! (is-eq (get status application) status-submitted) err-invalid-status)
    
    (map-set applications application-id
      (merge application 
        { 
          eligibility-verified: is-eligible,
          status: (if is-eligible status-under-review status-rejected)
        }
      )
    )
    (ok true)
  )
)

(define-public (record-appraisal
  (application-id uint)
  (appraised-value uint)
  (methodology (string-ascii 200))
  (market-conditions (string-ascii 200))
)
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-not-found))
      (appraisal-id (+ (var-get appraisal-counter) u1))
    )
    (asserts! (is-appraiser tx-sender) err-unauthorized)
    (asserts! (is-eq (get status application) status-under-review) err-invalid-status)
    (asserts! (> appraised-value u0) err-invalid-input)
    
    (map-set appraisals appraisal-id
      {
        appraisal-id: appraisal-id,
        application-id: application-id,
        appraiser: tx-sender,
        appraised-value: appraised-value,
        methodology: methodology,
        appraisal-date: stacks-block-height,
        market-conditions: market-conditions
      }
    )
    
    (map-set application-appraisals application-id appraisal-id)
    (map-set applications application-id (merge application { status: status-appraised }))
    (var-set appraisal-counter appraisal-id)
    (ok appraisal-id)
  )
)

(define-public (approve-application
  (application-id uint)
  (buyback-amount uint)
  (payment-schedule (string-ascii 100))
  (conditions (string-ascii 300))
)
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-not-found))
      (current-budget (var-get program-budget))
    )
    (asserts! (is-administrator tx-sender) err-unauthorized)
    (asserts! (is-eq (get status application) status-appraised) err-invalid-status)
    (asserts! (>= current-budget buyback-amount) err-insufficient-funds)
    
    (map-set approvals application-id
      {
        application-id: application-id,
        approved-by: tx-sender,
        approval-date: stacks-block-height,
        buyback-amount: buyback-amount,
        payment-schedule: payment-schedule,
        conditions: conditions
      }
    )
    
    (map-set applications application-id (merge application { status: status-approved }))
    (ok true)
  )
)

(define-public (initiate-retirement
  (application-id uint)
  (disposal-method (string-ascii 100))
)
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-not-found))
    )
    (asserts! (is-administrator tx-sender) err-unauthorized)
    (asserts! (is-eq (get status application) status-approved) err-invalid-status)
    
    (map-set applications application-id
      (merge application { status: status-retirement-initiated })
    )
    (ok true)
  )
)

(define-public (complete-retirement
  (application-id uint)
  (disposal-method (string-ascii 100))
  (documentation (string-ascii 200))
)
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-not-found))
      (capacity-reduction (get gross-tonnage application))
    )
    (asserts! (is-administrator tx-sender) err-unauthorized)
    (asserts! (is-eq (get status application) status-retirement-initiated) err-invalid-status)
    
    (map-set retirements application-id
      {
        application-id: application-id,
        retirement-date: stacks-block-height,
        disposal-method: disposal-method,
        verification-officer: tx-sender,
        documentation: documentation,
        capacity-reduction: capacity-reduction
      }
    )
    
    (var-set total-capacity-retired (+ (var-get total-capacity-retired) capacity-reduction))
    (map-set applications application-id (merge application { status: status-retired }))
    (ok true)
  )
)

(define-public (process-payment
  (application-id uint)
  (amount uint)
  (payment-method (string-ascii 50))
  (transaction-ref (string-ascii 100))
)
  (let
    (
      (application (unwrap! (map-get? applications application-id) err-not-found))
      (approval (unwrap! (map-get? approvals application-id) err-not-found))
      (current-budget (var-get program-budget))
    )
    (asserts! (is-administrator tx-sender) err-unauthorized)
    (asserts! (is-eq (get status application) status-retired) err-invalid-status)
    (asserts! (<= amount (get buyback-amount approval)) err-invalid-input)
    (asserts! (>= current-budget amount) err-insufficient-funds)
    
    (map-set payments application-id
      {
        application-id: application-id,
        amount-paid: amount,
        payment-date: stacks-block-height,
        payment-method: payment-method,
        processed-by: tx-sender,
        transaction-ref: transaction-ref
      }
    )
    
    (var-set program-budget (- current-budget amount))
    (map-set applications application-id (merge application { status: status-payment-processed }))
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-application-details (application-id uint))
  (ok (map-get? applications application-id))
)

(define-read-only (get-appraisal-details (appraisal-id uint))
  (ok (map-get? appraisals appraisal-id))
)

(define-read-only (get-appraisal-by-application (application-id uint))
  (let
    (
      (appraisal-id (map-get? application-appraisals application-id))
    )
    (match appraisal-id
      id (ok (map-get? appraisals id))
      (ok none)
    )
  )
)

(define-read-only (get-approval-details (application-id uint))
  (ok (map-get? approvals application-id))
)

(define-read-only (get-retirement-details (application-id uint))
  (ok (map-get? retirements application-id))
)

(define-read-only (get-payment-details (application-id uint))
  (ok (map-get? payments application-id))
)

(define-read-only (check-application-status (application-id uint))
  (ok (get status (unwrap! (map-get? applications application-id) err-not-found)))
)

(define-read-only (is-registered-administrator (account principal))
  (ok (is-administrator account))
)

(define-read-only (is-registered-appraiser (account principal))
  (ok (is-appraiser account))
)

(define-read-only (get-total-applications)
  (ok (var-get application-counter))
)

(define-read-only (get-total-capacity-retired)
  (ok (var-get total-capacity-retired))
)

(define-read-only (get-program-budget)
  (ok (var-get program-budget))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: vessel-buyback-coordinator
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

