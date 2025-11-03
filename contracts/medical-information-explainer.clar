;; Medical Information Explainer Smart Contract
;; Translates complex medical terminology into patient-friendly language

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-input (err u204))

;; Data Variables
(define-data-var term-count uint u0)
(define-data-var explanation-count uint u0)
(define-data-var visit-summary-count uint u0)
(define-data-var medication-info-count uint u0)

;; Medical Terminology Dictionary
(define-map medical-terms
  { term-id: uint }
  {
    medical-term: (string-ascii 100),
    simple-explanation: (string-ascii 500),
    category: (string-ascii 50),
    severity-level: uint,
    common-usage: (string-ascii 200),
    active: bool
  }
)

;; Medical Term Index (for lookup by term)
(define-map term-index
  { term: (string-ascii 100) }
  { term-id: uint }
)

;; Patient Explanations History
(define-map patient-explanations
  { patient: principal, explanation-id: uint }
  {
    term-id: uint,
    context: (string-ascii 200),
    timestamp: uint,
    helpful: bool
  }
)

;; Doctor Visit Summaries
(define-map visit-summaries
  { summary-id: uint }
  {
    patient: principal,
    visit-date: uint,
    diagnosis: (string-ascii 200),
    treatment-plan: (string-ascii 500),
    follow-up-needed: bool,
    follow-up-date: uint,
    created-at: uint
  }
)

;; Medication Information
(define-map medication-info
  { medication-id: uint }
  {
    medication-name: (string-ascii 100),
    purpose: (string-ascii 300),
    dosage-instructions: (string-ascii 300),
    side-effects: (string-ascii 400),
    contraindications: (string-ascii 300),
    active: bool
  }
)

;; Patient Medication Records
(define-map patient-medications
  { patient: principal, medication-id: uint }
  {
    prescribed-date: uint,
    duration: uint,
    notes: (string-ascii 200),
    active: bool
  }
)

;; Condition Information
(define-map condition-info
  { condition-name: (string-ascii 100) }
  {
    simple-description: (string-ascii 500),
    common-symptoms: (string-ascii 400),
    treatment-options: (string-ascii 500),
    prevention-tips: (string-ascii 400),
    severity: uint
  }
)

;; Read-only functions

(define-read-only (get-medical-term (term-id uint))
  (map-get? medical-terms { term-id: term-id })
)

(define-read-only (lookup-term-by-name (term (string-ascii 100)))
  (match (map-get? term-index { term: term })
    index-data (get-medical-term (get term-id index-data))
    none
  )
)

(define-read-only (get-term-count)
  (ok (var-get term-count))
)

(define-read-only (get-patient-explanation (patient principal) (explanation-id uint))
  (map-get? patient-explanations { patient: patient, explanation-id: explanation-id })
)

(define-read-only (get-visit-summary (summary-id uint))
  (map-get? visit-summaries { summary-id: summary-id })
)

(define-read-only (get-medication-info (medication-id uint))
  (map-get? medication-info { medication-id: medication-id })
)

(define-read-only (get-patient-medication (patient principal) (medication-id uint))
  (map-get? patient-medications { patient: patient, medication-id: medication-id })
)

(define-read-only (get-condition-info (condition-name (string-ascii 100)))
  (map-get? condition-info { condition-name: condition-name })
)

;; Public functions

(define-public (add-medical-term
  (medical-term (string-ascii 100))
  (simple-explanation (string-ascii 500))
  (category (string-ascii 50))
  (severity-level uint)
  (common-usage (string-ascii 200))
)
  (let
    (
      (new-term-id (+ (var-get term-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? term-index { term: medical-term })) err-already-exists)
    (map-set medical-terms
      { term-id: new-term-id }
      {
        medical-term: medical-term,
        simple-explanation: simple-explanation,
        category: category,
        severity-level: severity-level,
        common-usage: common-usage,
        active: true
      }
    )
    (map-set term-index
      { term: medical-term }
      { term-id: new-term-id }
    )
    (var-set term-count new-term-id)
    (ok new-term-id)
  )
)

(define-public (request-explanation
  (term-id uint)
  (context (string-ascii 200))
)
  (let
    (
      (new-explanation-id (+ (var-get explanation-count) u1))
    )
    (asserts! (is-some (get-medical-term term-id)) err-not-found)
    (map-set patient-explanations
      { patient: tx-sender, explanation-id: new-explanation-id }
      {
        term-id: term-id,
        context: context,
        timestamp: stacks-block-height,
        helpful: true
      }
    )
    (var-set explanation-count new-explanation-id)
    (ok new-explanation-id)
  )
)

(define-public (mark-explanation-helpful
  (explanation-id uint)
  (helpful bool)
)
  (let
    (
      (explanation-data (unwrap! (get-patient-explanation tx-sender explanation-id) err-not-found))
    )
    (map-set patient-explanations
      { patient: tx-sender, explanation-id: explanation-id }
      (merge explanation-data { helpful: helpful })
    )
    (ok true)
  )
)

(define-public (create-visit-summary
  (patient principal)
  (visit-date uint)
  (diagnosis (string-ascii 200))
  (treatment-plan (string-ascii 500))
  (follow-up-needed bool)
  (follow-up-date uint)
)
  (let
    (
      (new-summary-id (+ (var-get visit-summary-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set visit-summaries
      { summary-id: new-summary-id }
      {
        patient: patient,
        visit-date: visit-date,
        diagnosis: diagnosis,
        treatment-plan: treatment-plan,
        follow-up-needed: follow-up-needed,
        follow-up-date: follow-up-date,
        created-at: stacks-block-height
      }
    )
    (var-set visit-summary-count new-summary-id)
    (ok new-summary-id)
  )
)

(define-public (add-medication-info
  (medication-name (string-ascii 100))
  (purpose (string-ascii 300))
  (dosage-instructions (string-ascii 300))
  (side-effects (string-ascii 400))
  (contraindications (string-ascii 300))
)
  (let
    (
      (new-medication-id (+ (var-get medication-info-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set medication-info
      { medication-id: new-medication-id }
      {
        medication-name: medication-name,
        purpose: purpose,
        dosage-instructions: dosage-instructions,
        side-effects: side-effects,
        contraindications: contraindications,
        active: true
      }
    )
    (var-set medication-info-count new-medication-id)
    (ok new-medication-id)
  )
)

(define-public (assign-medication-to-patient
  (medication-id uint)
  (prescribed-date uint)
  (duration uint)
  (notes (string-ascii 200))
)
  (begin
    (asserts! (is-some (get-medication-info medication-id)) err-not-found)
    (map-set patient-medications
      { patient: tx-sender, medication-id: medication-id }
      {
        prescribed-date: prescribed-date,
        duration: duration,
        notes: notes,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (update-medication-status
  (medication-id uint)
  (active bool)
)
  (let
    (
      (patient-med-data (unwrap! (get-patient-medication tx-sender medication-id) err-not-found))
    )
    (map-set patient-medications
      { patient: tx-sender, medication-id: medication-id }
      (merge patient-med-data { active: active })
    )
    (ok true)
  )
)

(define-public (add-condition-info
  (condition-name (string-ascii 100))
  (simple-description (string-ascii 500))
  (common-symptoms (string-ascii 400))
  (treatment-options (string-ascii 500))
  (prevention-tips (string-ascii 400))
  (severity uint)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= severity u10) err-invalid-input)
    (map-set condition-info
      { condition-name: condition-name }
      {
        simple-description: simple-description,
        common-symptoms: common-symptoms,
        treatment-options: treatment-options,
        prevention-tips: prevention-tips,
        severity: severity
      }
    )
    (ok true)
  )
)

(define-public (update-medical-term
  (term-id uint)
  (simple-explanation (string-ascii 500))
)
  (let
    (
      (term-data (unwrap! (get-medical-term term-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set medical-terms
      { term-id: term-id }
      (merge term-data { simple-explanation: simple-explanation })
    )
    (ok true)
  )
)

(define-public (deactivate-medical-term (term-id uint))
  (let
    (
      (term-data (unwrap! (get-medical-term term-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set medical-terms
      { term-id: term-id }
      (merge term-data { active: false })
    )
    (ok true)
  )
)

(define-public (deactivate-medication (medication-id uint))
  (let
    (
      (medication-data (unwrap! (get-medication-info medication-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set medication-info
      { medication-id: medication-id }
      (merge medication-data { active: false })
    )
    (ok true)
  )
)


;; title: medical-information-explainer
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

