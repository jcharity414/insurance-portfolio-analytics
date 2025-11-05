;; Portfolio Manager Contract
;; Manages insurance portfolio analytics with risk modeling and performance tracking

(define-map portfolios
  { portfolio-id: uint }
  {
    portfolio-name: (string-ascii 128),
    owner: principal,
    total-value: uint,
    risk-score: uint,
    performance-rating: uint,
    created-at: uint,
    status: (string-ascii 20)
  }
)

(define-map portfolio-holdings
  { portfolio-id: uint, holding-id: uint }
  {
    asset-type: (string-ascii 64),
    asset-value: uint,
    risk-level: uint,
    allocation-percentage: uint,
    added-at: uint
  }
)

(define-map risk-assessments
  { portfolio-id: uint, assessment-id: uint }
  {
    assessed-by: principal,
    risk-score: uint,
    assessment-date: uint,
    notes: (string-ascii 256),
    methodology: (string-ascii 64)
  }
)

(define-data-var portfolio-counter uint u0)
(define-data-var holding-counter uint u0)
(define-data-var assessment-counter uint u0)

(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-score (err u102))
(define-constant err-invalid-percentage (err u103))

(define-public (create-portfolio (portfolio-name (string-ascii 128)))
  (let
    (
      (new-id (+ (var-get portfolio-counter) u1))
    )
    (map-set portfolios
      { portfolio-id: new-id }
      {
        portfolio-name: portfolio-name,
        owner: tx-sender,
        total-value: u0,
        risk-score: u0,
        performance-rating: u0,
        created-at: stacks-block-height,
        status: "active"
      }
    )
    (var-set portfolio-counter new-id)
    (ok new-id)
  )
)

(define-public (add-holding
  (portfolio-id uint)
  (asset-type (string-ascii 64))
  (asset-value uint)
  (risk-level uint)
  (allocation-percentage uint))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (new-holding-id (+ (var-get holding-counter) u1))
    )
    (asserts! (is-eq tx-sender (get owner portfolio)) err-unauthorized)
    (asserts! (<= risk-level u100) err-invalid-score)
    (asserts! (<= allocation-percentage u100) err-invalid-percentage)
    (map-set portfolio-holdings
      { portfolio-id: portfolio-id, holding-id: new-holding-id }
      {
        asset-type: asset-type,
        asset-value: asset-value,
        risk-level: risk-level,
        allocation-percentage: allocation-percentage,
        added-at: stacks-block-height
      }
    )
    (map-set portfolios
      { portfolio-id: portfolio-id }
      (merge portfolio { total-value: (+ (get total-value portfolio) asset-value) })
    )
    (var-set holding-counter new-holding-id)
    (ok new-holding-id)
  )
)

(define-public (submit-risk-assessment
  (portfolio-id uint)
  (risk-score uint)
  (notes (string-ascii 256))
  (methodology (string-ascii 64)))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (new-assessment-id (+ (var-get assessment-counter) u1))
    )
    (asserts! (<= risk-score u100) err-invalid-score)
    (map-set risk-assessments
      { portfolio-id: portfolio-id, assessment-id: new-assessment-id }
      {
        assessed-by: tx-sender,
        risk-score: risk-score,
        assessment-date: stacks-block-height,
        notes: notes,
        methodology: methodology
      }
    )
    (map-set portfolios
      { portfolio-id: portfolio-id }
      (merge portfolio { risk-score: risk-score })
    )
    (var-set assessment-counter new-assessment-id)
    (ok new-assessment-id)
  )
)

(define-public (update-performance-rating (portfolio-id uint) (rating uint))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner portfolio)) err-unauthorized)
    (asserts! (<= rating u100) err-invalid-score)
    (map-set portfolios
      { portfolio-id: portfolio-id }
      (merge portfolio { performance-rating: rating })
    )
    (ok true)
  )
)

(define-public (update-portfolio-status (portfolio-id uint) (new-status (string-ascii 20)))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner portfolio)) err-unauthorized)
    (map-set portfolios
      { portfolio-id: portfolio-id }
      (merge portfolio { status: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-portfolio (portfolio-id uint))
  (map-get? portfolios { portfolio-id: portfolio-id })
)

(define-read-only (get-holding (portfolio-id uint) (holding-id uint))
  (map-get? portfolio-holdings { portfolio-id: portfolio-id, holding-id: holding-id })
)

(define-read-only (get-risk-assessment (portfolio-id uint) (assessment-id uint))
  (map-get? risk-assessments { portfolio-id: portfolio-id, assessment-id: assessment-id })
)

(define-read-only (get-portfolio-count)
  (ok (var-get portfolio-counter))
)


;; title: portfolio-manager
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

