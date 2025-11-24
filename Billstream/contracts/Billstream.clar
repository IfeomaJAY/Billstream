;; Billstream - Automated Invoice Settlement Protocol
;; A decentralized system for creating and managing invoices on Stacks

;; Constants
(define-constant deployer tx-sender)
(define-constant err-deployer-only (err u100))
(define-constant err-invoice-not-found (err u101))
(define-constant err-forbidden (err u102))
(define-constant err-invoice-closed (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-invoice-overdue (err u105))

;; Data Variables
(define-data-var invoice-counter uint u0)

;; Invoice Status Types
(define-constant status-active u0)
(define-constant status-completed u1)
(define-constant status-voided u2)

;; Data Maps
(define-map invoices
  { invoice-id: uint }
  {
    issuer: principal,
    client: (optional principal),
    total: uint,
    details: (string-ascii 256),
    status: uint,
    issued: uint,
    due: uint,
    completed: (optional uint),
    payer: (optional principal)
  }
)

(define-map issuer-invoices
  { issuer: principal, invoice-id: uint }
  { active: bool }
)

(define-map client-invoices
  { client: principal, invoice-id: uint }
  { active: bool }
)

;; Read-only functions

(define-read-only (fetch-invoice (invoice-id uint))
  (map-get? invoices { invoice-id: invoice-id })
)

(define-read-only (fetch-invoice-counter)
  (var-get invoice-counter)
)

(define-read-only (check-completed (invoice-id uint))
  (match (map-get? invoices { invoice-id: invoice-id })
    invoice (is-eq (get status invoice) status-completed)
    false
  )
)

(define-read-only (check-overdue (invoice-id uint))
  (match (map-get? invoices { invoice-id: invoice-id })
    invoice (> stacks-block-height (get due invoice))
    false
  )
)

;; Public functions

(define-public (issue-invoice 
  (total uint)
  (details (string-ascii 256))
  (due uint)
  (client (optional principal))
)
  (let
    (
      (invoice-id (+ (var-get invoice-counter) u1))
    )
    (asserts! (> total u0) err-invalid-data)
    (asserts! (> due stacks-block-height) err-invalid-data)
    
    (map-set invoices
      { invoice-id: invoice-id }
      {
        issuer: tx-sender,
        client: client,
        total: total,
        details: details,
        status: status-active,
        issued: stacks-block-height,
        due: due,
        completed: none,
        payer: none
      }
    )
    
    (map-set issuer-invoices
      { issuer: tx-sender, invoice-id: invoice-id }
      { active: true }
    )
    
    ;; If client is specified, add to their invoice list
    (match client
      assigned-client (map-set client-invoices
        { client: assigned-client, invoice-id: invoice-id }
        { active: true }
      )
      true
    )
    
    (var-set invoice-counter invoice-id)
    (ok invoice-id)
  )
)

(define-public (complete-invoice (invoice-id uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices { invoice-id: invoice-id }) err-invoice-not-found))
      (total (get total invoice))
    )
    ;; Check invoice is not already completed
    (asserts! (is-eq (get status invoice) status-active) err-invoice-closed)
    
    ;; Check invoice is not overdue
    (asserts! (<= stacks-block-height (get due invoice)) err-invoice-overdue)
    
    ;; If client is specified, ensure only they can complete
    (match (get client invoice)
      assigned-client (asserts! (is-eq tx-sender assigned-client) err-forbidden)
      true
    )
    
    ;; Transfer STX from payer to issuer
    (try! (stx-transfer? total tx-sender (get issuer invoice)))
    
    ;; Update invoice status
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice {
        status: status-completed,
        completed: (some stacks-block-height),
        payer: (some tx-sender)
      })
    )
    
    ;; Add to client's completed invoices if not already tracked
    (map-set client-invoices
      { client: tx-sender, invoice-id: invoice-id }
      { active: true }
    )
    
    (ok true)
  )
)

(define-public (void-invoice (invoice-id uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices { invoice-id: invoice-id }) err-invoice-not-found))
    )
    ;; Only issuer can void
    (asserts! (is-eq tx-sender (get issuer invoice)) err-forbidden)
    
    ;; Can only void active invoices
    (asserts! (is-eq (get status invoice) status-active) err-invoice-closed)
    
    ;; Update invoice status
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: status-voided })
    )
    
    (ok true)
  )
)

(define-public (revise-due-date (invoice-id uint) (new-due uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices { invoice-id: invoice-id }) err-invoice-not-found))
    )
    ;; Only issuer can revise
    (asserts! (is-eq tx-sender (get issuer invoice)) err-forbidden)
    
    ;; Can only revise active invoices
    (asserts! (is-eq (get status invoice) status-active) err-invoice-closed)
    
    ;; New due date must be in the future
    (asserts! (> new-due stacks-block-height) err-invalid-data)
    
    ;; Update due date
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { due: new-due })
    )
    
    (ok true)
  )
)