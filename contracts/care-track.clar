;; CareTrack - Elder Care Contract System
;; This contract manages elder care services, tracking caregivers, duties, and payments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-duty-not-completed (err u106))
(define-constant err-already-paid (err u107))
(define-constant err-invalid-rating (err u108))
(define-constant err-caregiver-inactive (err u109))

;; Data Variables
(define-data-var patient-id-nonce uint u0)
(define-data-var caregiver-id-nonce uint u0)
(define-data-var duty-id-nonce uint u0)
(define-data-var report-id-nonce uint u0)

;; Data Maps

;; Patient records
(define-map patients
  { patient-id: uint }
  {
    name: (string-ascii 100),
    age: uint,
    medical-conditions: (string-ascii 500),
    care-requirements: (string-ascii 500),
    guardian: principal,
    emergency-contact: (string-ascii 100),
    registered-at: uint,
    active: bool
  }
)

;; Caregiver records
(define-map caregivers
  { caregiver-id: uint }
  {
    name: (string-ascii 100),
    principal-address: principal,
    qualifications: (string-ascii 500),
    hourly-rate: uint,
    total-earnings: uint,
    total-ratings: uint,
    rating-count: uint,
    registered-at: uint,
    active: bool
  }
)

;; Caregiver principal to ID mapping
(define-map caregiver-principals
  { principal-address: principal }
  { caregiver-id: uint }
)

;; Duty assignments
(define-map duties
  { duty-id: uint }
  {
    patient-id: uint,
    caregiver-id: uint,
    duty-type: (string-ascii 200),
    scheduled-date: uint,
    hours-worked: uint,
    status: (string-ascii 20),
    payment-amount: uint,
    assigned-at: uint,
    completed-at: uint,
    paid: bool
  }
)

;; Care reports
(define-map care-reports
  { report-id: uint }
  {
    duty-id: uint,
    caregiver-id: uint,
    patient-id: uint,
    report-content: (string-ascii 1000),
    submitted-at: uint
  }
)

;; Patient care history counter
(define-map patient-duty-count
  { patient-id: uint }
  { count: uint }
)

;; Caregiver earnings tracking
(define-map caregiver-earnings
  { caregiver-id: uint }
  { pending: uint, withdrawn: uint }
)

;; Read-only functions

(define-read-only (get-patient-info (patient-id uint))
  (map-get? patients { patient-id: patient-id })
)

(define-read-only (get-caregiver-info (caregiver-id uint))
  (map-get? caregivers { caregiver-id: caregiver-id })
)

(define-read-only (get-duty-details (duty-id uint))
  (map-get? duties { duty-id: duty-id })
)

(define-read-only (get-caregiver-by-principal (principal-address principal))
  (map-get? caregiver-principals { principal-address: principal-address })
)

(define-read-only (get-caregiver-earnings (caregiver-id uint))
  (map-get? caregiver-earnings { caregiver-id: caregiver-id })
)

(define-read-only (get-patient-care-history (patient-id uint))
  (default-to { count: u0 }
    (map-get? patient-duty-count { patient-id: patient-id }))
)

(define-read-only (get-care-report (report-id uint))
  (map-get? care-reports { report-id: report-id })
)

(define-read-only (get-contract-owner)
  contract-owner
)

;; Private functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (calculate-payment (hourly-rate uint) (hours-worked uint))
  (* hourly-rate hours-worked)
)

(define-private (update-caregiver-rating (caregiver-id uint) (new-rating uint))
  (let (
    (caregiver (unwrap! (map-get? caregivers { caregiver-id: caregiver-id }) false))
    (current-total (get total-ratings caregiver))
    (current-count (get rating-count caregiver))
    (new-total (+ current-total new-rating))
    (new-count (+ current-count u1))
  )
    (map-set caregivers
      { caregiver-id: caregiver-id }
      (merge caregiver {
        total-ratings: new-total,
        rating-count: new-count
      })
    )
    true
  )
)

;; Public functions

;; Register a new patient
(define-public (register-patient 
  (name (string-ascii 100))
  (age uint)
  (medical-conditions (string-ascii 500))
  (care-requirements (string-ascii 500))
  (emergency-contact (string-ascii 100)))
  (let (
    (new-patient-id (+ (var-get patient-id-nonce) u1))
  )
    (asserts! (> age u0) err-invalid-input)
    (asserts! (> (len name) u0) err-invalid-input)
    
    (map-set patients
      { patient-id: new-patient-id }
      {
        name: name,
        age: age,
        medical-conditions: medical-conditions,
        care-requirements: care-requirements,
        guardian: tx-sender,
        emergency-contact: emergency-contact,
        registered-at: stacks-block-height,
        active: true
      }
    )
    
    (map-set patient-duty-count
      { patient-id: new-patient-id }
      { count: u0 }
    )
    
    (var-set patient-id-nonce new-patient-id)
    (ok new-patient-id)
  )
)

;; Register a new caregiver
(define-public (register-caregiver
  (name (string-ascii 100))
  (principal-address principal)
  (qualifications (string-ascii 500))
  (hourly-rate uint))
  (let (
    (new-caregiver-id (+ (var-get caregiver-id-nonce) u1))
  )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> hourly-rate u0) err-invalid-input)
    (asserts! (is-none (map-get? caregiver-principals { principal-address: principal-address }))
      err-already-exists)
    
    (map-set caregivers
      { caregiver-id: new-caregiver-id }
      {
        name: name,
        principal-address: principal-address,
        qualifications: qualifications,
        hourly-rate: hourly-rate,
        total-earnings: u0,
        total-ratings: u0,
        rating-count: u0,
        registered-at: stacks-block-height,
        active: true
      }
    )
    
    (map-set caregiver-principals
      { principal-address: principal-address }
      { caregiver-id: new-caregiver-id }
    )
    
    (map-set caregiver-earnings
      { caregiver-id: new-caregiver-id }
      { pending: u0, withdrawn: u0 }
    )
    
    (var-set caregiver-id-nonce new-caregiver-id)
    (ok new-caregiver-id)
  )
)

;; Update caregiver hourly rate
(define-public (update-caregiver-rate (caregiver-id uint) (new-rate uint))
  (let (
    (caregiver (unwrap! (map-get? caregivers { caregiver-id: caregiver-id }) err-not-found))
  )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> new-rate u0) err-invalid-input)
    
    (map-set caregivers
      { caregiver-id: caregiver-id }
      (merge caregiver { hourly-rate: new-rate })
    )
    (ok true)
  )
)

;; Set or update emergency contact for patient
(define-public (set-emergency-contact (patient-id uint) (emergency-contact (string-ascii 100)))
  (let (
    (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get guardian patient)) err-unauthorized)
    (asserts! (> (len emergency-contact) u0) err-invalid-input)
    
    (map-set patients
      { patient-id: patient-id }
      (merge patient { emergency-contact: emergency-contact })
    )
    (ok true)
  )
)

;; Assign a duty to a caregiver
(define-public (assign-duty
  (patient-id uint)
  (caregiver-id uint)
  (duty-type (string-ascii 200))
  (scheduled-date uint))
  (let (
    (new-duty-id (+ (var-get duty-id-nonce) u1))
    (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
    (caregiver (unwrap! (map-get? caregivers { caregiver-id: caregiver-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get guardian patient)) err-unauthorized)
    (asserts! (get active caregiver) err-caregiver-inactive)
    (asserts! (> (len duty-type) u0) err-invalid-input)
    
    (map-set duties
      { duty-id: new-duty-id }
      {
        patient-id: patient-id,
        caregiver-id: caregiver-id,
        duty-type: duty-type,
        scheduled-date: scheduled-date,
        hours-worked: u0,
        status: "assigned",
        payment-amount: u0,
        assigned-at: stacks-block-height,
        completed-at: u0,
        paid: false
      }
    )
    
    (var-set duty-id-nonce new-duty-id)
    (ok new-duty-id)
  )
)

;; Complete a duty and record hours worked
(define-public (complete-duty (duty-id uint) (hours-worked uint))
  (let (
    (duty (unwrap! (map-get? duties { duty-id: duty-id }) err-not-found))
    (caregiver-principal-data (unwrap! (map-get? caregiver-principals { principal-address: tx-sender }) err-unauthorized))
    (caregiver-id (get caregiver-id caregiver-principal-data))
    (caregiver (unwrap! (map-get? caregivers { caregiver-id: caregiver-id }) err-not-found))
    (payment (calculate-payment (get hourly-rate caregiver) hours-worked))
    (patient-history (unwrap! (map-get? patient-duty-count { patient-id: (get patient-id duty) }) err-not-found))
  )
    (asserts! (is-eq caregiver-id (get caregiver-id duty)) err-unauthorized)
    (asserts! (is-eq (get status duty) "assigned") err-invalid-input)
    (asserts! (> hours-worked u0) err-invalid-input)
    
    (map-set duties
      { duty-id: duty-id }
      (merge duty {
        hours-worked: hours-worked,
        status: "completed",
        payment-amount: payment,
        completed-at: stacks-block-height
      })
    )
    
    (map-set patient-duty-count
      { patient-id: (get patient-id duty) }
      { count: (+ (get count patient-history) u1) }
    )
    
    (ok true)
  )
)

;; Submit a care report
(define-public (submit-care-report
  (duty-id uint)
  (report-content (string-ascii 1000)))
  (let (
    (new-report-id (+ (var-get report-id-nonce) u1))
    (duty (unwrap! (map-get? duties { duty-id: duty-id }) err-not-found))
    (caregiver-principal-data (unwrap! (map-get? caregiver-principals { principal-address: tx-sender }) err-unauthorized))
    (caregiver-id (get caregiver-id caregiver-principal-data))
  )
    (asserts! (is-eq caregiver-id (get caregiver-id duty)) err-unauthorized)
    (asserts! (is-eq (get status duty) "completed") err-duty-not-completed)
    (asserts! (> (len report-content) u0) err-invalid-input)
    
    (map-set care-reports
      { report-id: new-report-id }
      {
        duty-id: duty-id,
        caregiver-id: caregiver-id,
        patient-id: (get patient-id duty),
        report-content: report-content,
        submitted-at: stacks-block-height
      }
    )
    
    (var-set report-id-nonce new-report-id)
    (ok new-report-id)
  )
)

;; Rate a caregiver after service
(define-public (rate-caregiver (duty-id uint) (rating uint))
  (let (
    (duty (unwrap! (map-get? duties { duty-id: duty-id }) err-not-found))
    (patient (unwrap! (map-get? patients { patient-id: (get patient-id duty) }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get guardian patient)) err-unauthorized)
    (asserts! (is-eq (get status duty) "completed") err-duty-not-completed)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    
    (asserts! (update-caregiver-rating (get caregiver-id duty) rating) err-not-found)
    (ok true)
  )
)

;; Process payment for completed duty
(define-public (process-payment (duty-id uint))
  (let (
    (duty (unwrap! (map-get? duties { duty-id: duty-id }) err-not-found))
    (patient (unwrap! (map-get? patients { patient-id: (get patient-id duty) }) err-not-found))
    (caregiver (unwrap! (map-get? caregivers { caregiver-id: (get caregiver-id duty) }) err-not-found))
    (earnings (unwrap! (map-get? caregiver-earnings { caregiver-id: (get caregiver-id duty) }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get guardian patient)) err-unauthorized)
    (asserts! (is-eq (get status duty) "completed") err-duty-not-completed)
    (asserts! (not (get paid duty)) err-already-paid)
    (asserts! (> (get payment-amount duty) u0) err-invalid-input)
    
    (map-set duties
      { duty-id: duty-id }
      (merge duty { paid: true })
    )
    
    (map-set caregivers
      { caregiver-id: (get caregiver-id duty) }
      (merge caregiver {
        total-earnings: (+ (get total-earnings caregiver) (get payment-amount duty))
      })
    )
    
    (map-set caregiver-earnings
      { caregiver-id: (get caregiver-id duty) }
      {
        pending: (+ (get pending earnings) (get payment-amount duty)),
        withdrawn: (get withdrawn earnings)
      }
    )
    
    (ok true)
  )
)

;; Caregiver withdraws earnings
(define-public (withdraw-earnings (amount uint))
  (let (
    (caregiver-principal-data (unwrap! (map-get? caregiver-principals { principal-address: tx-sender }) err-unauthorized))
    (caregiver-id (get caregiver-id caregiver-principal-data))
    (earnings (unwrap! (map-get? caregiver-earnings { caregiver-id: caregiver-id }) err-not-found))
  )
    (asserts! (>= (get pending earnings) amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-input)
    
    (map-set caregiver-earnings
      { caregiver-id: caregiver-id }
      {
        pending: (- (get pending earnings) amount),
        withdrawn: (+ (get withdrawn earnings) amount)
      }
    )
    
    (ok true)
  )
)

;; Toggle caregiver active status
(define-public (toggle-caregiver-status (caregiver-id uint))
  (let (
    (caregiver (unwrap! (map-get? caregivers { caregiver-id: caregiver-id }) err-not-found))
  )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set caregivers
      { caregiver-id: caregiver-id }
      (merge caregiver { active: (not (get active caregiver)) })
    )
    (ok true)
  )
)

;; Toggle patient active status
(define-public (toggle-patient-status (patient-id uint))
  (let (
    (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
  )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get guardian patient))) err-unauthorized)
    
    (map-set patients
      { patient-id: patient-id }
      (merge patient { active: (not (get active patient)) })
    )
    (ok true)
  )
)

;; title: care-track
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

