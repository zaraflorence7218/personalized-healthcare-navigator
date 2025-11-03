;; Provider Recommendation Engine Smart Contract
;; Matches patients with appropriate healthcare providers based on condition and needs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-rating (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))

;; Data Variables
(define-data-var provider-count uint u0)
(define-data-var appointment-count uint u0)
(define-data-var referral-count uint u0)

;; Provider Data Structure
(define-map providers
  { provider-id: uint }
  {
    name: (string-ascii 100),
    specialization: (string-ascii 50),
    location: (string-ascii 100),
    accepts-insurance: bool,
    rating: uint,
    total-reviews: uint,
    success-rate: uint,
    cost-estimate: uint,
    available: bool,
    active: bool
  }
)

;; Patient Provider Matches
(define-map patient-matches
  { patient: principal, provider-id: uint }
  {
    condition: (string-ascii 100),
    match-score: uint,
    timestamp: uint,
    status: (string-ascii 20)
  }
)

;; Appointments
(define-map appointments
  { appointment-id: uint }
  {
    patient: principal,
    provider-id: uint,
    appointment-date: uint,
    status: (string-ascii 20),
    condition: (string-ascii 100),
    created-at: uint
  }
)

;; Referrals
(define-map referrals
  { referral-id: uint }
  {
    patient: principal,
    from-provider: uint,
    to-provider: uint,
    reason: (string-ascii 200),
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Provider Reviews
(define-map provider-reviews
  { provider-id: uint, patient: principal }
  {
    rating: uint,
    review-text: (string-ascii 500),
    timestamp: uint
  }
)

;; Read-only functions

(define-read-only (get-provider (provider-id uint))
  (map-get? providers { provider-id: provider-id })
)

(define-read-only (get-provider-count)
  (ok (var-get provider-count))
)

(define-read-only (get-patient-match (patient principal) (provider-id uint))
  (map-get? patient-matches { patient: patient, provider-id: provider-id })
)

(define-read-only (get-appointment (appointment-id uint))
  (map-get? appointments { appointment-id: appointment-id })
)

(define-read-only (get-referral (referral-id uint))
  (map-get? referrals { referral-id: referral-id })
)

(define-read-only (get-provider-review (provider-id uint) (patient principal))
  (map-get? provider-reviews { provider-id: provider-id, patient: patient })
)

(define-read-only (calculate-match-score (provider-id uint) (has-insurance bool) (urgency uint))
  (match (get-provider provider-id)
    provider-data
      (let
        (
          (base-score (get rating provider-data))
          (insurance-bonus (if (and has-insurance (get accepts-insurance provider-data)) u20 u0))
          (availability-bonus (if (get available provider-data) u15 u0))
          (success-bonus (/ (get success-rate provider-data) u10))
        )
        (ok (+ base-score insurance-bonus availability-bonus success-bonus))
      )
    (err err-not-found)
  )
)

;; Public functions

(define-public (register-provider
  (name (string-ascii 100))
  (specialization (string-ascii 50))
  (location (string-ascii 100))
  (accepts-insurance bool)
  (cost-estimate uint)
)
  (let
    (
      (new-provider-id (+ (var-get provider-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set providers
      { provider-id: new-provider-id }
      {
        name: name,
        specialization: specialization,
        location: location,
        accepts-insurance: accepts-insurance,
        rating: u50,
        total-reviews: u0,
        success-rate: u80,
        cost-estimate: cost-estimate,
        available: true,
        active: true
      }
    )
    (var-set provider-count new-provider-id)
    (ok new-provider-id)
  )
)

(define-public (create-patient-match
  (provider-id uint)
  (condition (string-ascii 100))
  (has-insurance bool)
)
  (let
    (
      (match-score-result (unwrap! (calculate-match-score provider-id has-insurance u5) err-invalid-rating))
    )
    (asserts! (is-some (get-provider provider-id)) err-not-found)
    (map-set patient-matches
      { patient: tx-sender, provider-id: provider-id }
      {
        condition: condition,
        match-score: match-score-result,
        timestamp: stacks-block-height,
        status: "matched"
      }
    )
    (ok match-score-result)
  )
)

(define-public (schedule-appointment
  (provider-id uint)
  (appointment-date uint)
  (condition (string-ascii 100))
)
  (let
    (
      (new-appointment-id (+ (var-get appointment-count) u1))
    )
    (asserts! (is-some (get-provider provider-id)) err-not-found)
    (map-set appointments
      { appointment-id: new-appointment-id }
      {
        patient: tx-sender,
        provider-id: provider-id,
        appointment-date: appointment-date,
        status: "scheduled",
        condition: condition,
        created-at: stacks-block-height
      }
    )
    (var-set appointment-count new-appointment-id)
    (ok new-appointment-id)
  )
)

(define-public (update-appointment-status
  (appointment-id uint)
  (new-status (string-ascii 20))
)
  (let
    (
      (appointment-data (unwrap! (get-appointment appointment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get patient appointment-data)) err-unauthorized)
    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment-data { status: new-status })
    )
    (ok true)
  )
)

(define-public (create-referral
  (from-provider uint)
  (to-provider uint)
  (reason (string-ascii 200))
)
  (let
    (
      (new-referral-id (+ (var-get referral-count) u1))
    )
    (asserts! (is-some (get-provider from-provider)) err-not-found)
    (asserts! (is-some (get-provider to-provider)) err-not-found)
    (map-set referrals
      { referral-id: new-referral-id }
      {
        patient: tx-sender,
        from-provider: from-provider,
        to-provider: to-provider,
        reason: reason,
        status: "pending",
        created-at: stacks-block-height
      }
    )
    (var-set referral-count new-referral-id)
    (ok new-referral-id)
  )
)

(define-public (submit-provider-review
  (provider-id uint)
  (rating uint)
  (review-text (string-ascii 500))
)
  (let
    (
      (provider-data (unwrap! (get-provider provider-id) err-not-found))
      (current-rating (get rating provider-data))
      (current-reviews (get total-reviews provider-data))
      (new-total-reviews (+ current-reviews u1))
      (new-rating (/ (+ (* current-rating current-reviews) rating) new-total-reviews))
    )
    (asserts! (<= rating u100) err-invalid-rating)
    (map-set provider-reviews
      { provider-id: provider-id, patient: tx-sender }
      {
        rating: rating,
        review-text: review-text,
        timestamp: stacks-block-height
      }
    )
    (map-set providers
      { provider-id: provider-id }
      (merge provider-data {
        rating: new-rating,
        total-reviews: new-total-reviews
      })
    )
    (ok new-rating)
  )
)

(define-public (update-provider-availability
  (provider-id uint)
  (available bool)
)
  (let
    (
      (provider-data (unwrap! (get-provider provider-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set providers
      { provider-id: provider-id }
      (merge provider-data { available: available })
    )
    (ok true)
  )
)

(define-public (update-provider-success-rate
  (provider-id uint)
  (success-rate uint)
)
  (let
    (
      (provider-data (unwrap! (get-provider provider-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= success-rate u100) err-invalid-rating)
    (map-set providers
      { provider-id: provider-id }
      (merge provider-data { success-rate: success-rate })
    )
    (ok true)
  )
)


;; title: provider-recommendation-engine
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

