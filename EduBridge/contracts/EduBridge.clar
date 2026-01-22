;; EduBridge - Educational Program Grants Tracking
;; Tracks student enrollment, program grants, and educational outcomes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-program-inactive (err u105))

;; Data Variables
(define-data-var program-counter uint u0)
(define-data-var student-counter uint u0)

;; Data Maps
(define-map programs
  { program-id: uint }
  {
    name: (string-ascii 100),
    institution: principal,
    grant-amount: uint,
    total-capacity: uint,
    enrolled-count: uint,
    active: bool
  }
)

(define-map students
  { student-id: uint }
  {
    wallet: principal,
    name: (string-ascii 100),
    program-id: uint,
    enrollment-date: uint,
    graduation-status: bool,
    outcome-score: uint
  }
)

(define-map student-by-wallet
  { wallet: principal }
  { student-id: uint }
)

(define-map program-admins
  { program-id: uint, admin: principal }
  { authorized: bool }
)

;; Read-only functions
(define-read-only (get-program (program-id uint))
  (map-get? programs { program-id: program-id })
)

(define-read-only (get-student (student-id uint))
  (map-get? students { student-id: student-id })
)

(define-read-only (get-student-by-wallet (wallet principal))
  (match (map-get? student-by-wallet { wallet: wallet })
    entry (map-get? students { student-id: (get student-id entry) })
    none
  )
)

(define-read-only (get-program-count)
  (var-get program-counter)
)

(define-read-only (get-student-count)
  (var-get student-counter)
)

(define-read-only (is-program-admin (program-id uint) (admin principal))
  (default-to false 
    (get authorized (map-get? program-admins { program-id: program-id, admin: admin }))
  )
)

;; Private functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Public functions
(define-public (create-program (name (string-ascii 100)) (grant-amount uint) (capacity uint))
  (let
    (
      (new-id (+ (var-get program-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> grant-amount u0) err-invalid-amount)
    
    (map-set programs
      { program-id: new-id }
      {
        name: name,
        institution: tx-sender,
        grant-amount: grant-amount,
        total-capacity: capacity,
        enrolled-count: u0,
        active: true
      }
    )
    
    (map-set program-admins
      { program-id: new-id, admin: tx-sender }
      { authorized: true }
    )
    
    (var-set program-counter new-id)
    (ok new-id)
  )
)

(define-public (add-program-admin (program-id uint) (new-admin principal))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-program-admin program-id tx-sender)) err-unauthorized)
    
    (map-set program-admins
      { program-id: program-id, admin: new-admin }
      { authorized: true }
    )
    (ok true)
  )
)

(define-public (enroll-student (program-id uint) (student-name (string-ascii 100)) (student-wallet principal))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
      (new-student-id (+ (var-get student-counter) u1))
    )
    (asserts! (is-program-admin program-id tx-sender) err-unauthorized)
    (asserts! (get active program) err-program-inactive)
    (asserts! (is-none (map-get? student-by-wallet { wallet: student-wallet })) err-already-exists)
    (asserts! (< (get enrolled-count program) (get total-capacity program)) err-invalid-amount)
    
    (map-set students
      { student-id: new-student-id }
      {
        wallet: student-wallet,
        name: student-name,
        program-id: program-id,
        enrollment-date: stacks-block-height,
        graduation-status: false,
        outcome-score: u0
      }
    )
    
    (map-set student-by-wallet
      { wallet: student-wallet }
      { student-id: new-student-id }
    )
    
    (map-set programs
      { program-id: program-id }
      (merge program { enrolled-count: (+ (get enrolled-count program) u1) })
    )
    
    (var-set student-counter new-student-id)
    (ok new-student-id)
  )
)

(define-public (update-student-outcome (student-id uint) (outcome-score uint) (graduated bool))
  (let
    (
      (student (unwrap! (map-get? students { student-id: student-id }) err-not-found))
    )
    (asserts! (is-program-admin (get program-id student) tx-sender) err-unauthorized)
    
    (map-set students
      { student-id: student-id }
      (merge student { 
        outcome-score: outcome-score,
        graduation-status: graduated
      })
    )
    (ok true)
  )
)

(define-public (toggle-program-status (program-id uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (is-program-admin program-id tx-sender) err-unauthorized)
    
    (map-set programs
      { program-id: program-id }
      (merge program { active: (not (get active program)) })
    )
    (ok true)
  )
)

(define-public (update-grant-amount (program-id uint) (new-amount uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> new-amount u0) err-invalid-amount)
    
    (map-set programs
      { program-id: program-id }
      (merge program { grant-amount: new-amount })
    )
    (ok true)
  )
)