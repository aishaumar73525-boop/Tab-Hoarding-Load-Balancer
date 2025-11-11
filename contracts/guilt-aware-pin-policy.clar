;; guilt-aware-pin-policy
;; Pins tabs you feel bad closing but will never read

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-guilt-score (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-threshold (err u105))
(define-constant err-tab-limit-reached (err u106))

;; Data Variables
(define-data-var tab-counter uint u0)
(define-data-var global-guilt-threshold uint u75)
(define-data-var max-tabs-per-user uint u200)

;; Data Maps
(define-map tabs
  { tab-id: uint }
  {
    owner: principal,
    url: (string-ascii 256),
    title: (string-ascii 128),
    guilt-score: uint,
    is-pinned: bool,
    created-at: uint,
    last-accessed: uint,
    pin-reason: (string-ascii 64)
  }
)

(define-map user-settings
  { user: principal }
  {
    guilt-threshold: uint,
    auto-pin-enabled: bool,
    total-tabs: uint,
    pinned-count: uint
  }
)

(define-map user-tab-index
  { user: principal, index: uint }
  { tab-id: uint }
)

(define-map guilt-history
  { tab-id: uint, timestamp: uint }
  { guilt-score: uint }
)

;; Private Functions
(define-private (is-tab-owner (tab-id uint) (user principal))
  (match (map-get? tabs { tab-id: tab-id })
    tab (is-eq (get owner tab) user)
    false
  )
)

(define-private (calculate-guilt-decay (elapsed-blocks uint))
  (if (> elapsed-blocks u1000)
    u5
    (if (> elapsed-blocks u500)
      u3
      (if (> elapsed-blocks u100)
        u1
        u0
      )
    )
  )
)

(define-private (should-auto-pin (guilt-score uint) (user principal))
  (let
    (
      (settings (unwrap! (map-get? user-settings { user: user }) false))
      (threshold (get guilt-threshold settings))
      (auto-enabled (get auto-pin-enabled settings))
    )
    (and auto-enabled (>= guilt-score threshold))
  )
)

(define-private (increment-user-tab-count (user principal))
  (let
    (
      (current-settings (default-to 
        { guilt-threshold: (var-get global-guilt-threshold), auto-pin-enabled: true, total-tabs: u0, pinned-count: u0 }
        (map-get? user-settings { user: user })
      ))
    )
    (map-set user-settings
      { user: user }
      (merge current-settings { total-tabs: (+ (get total-tabs current-settings) u1) })
    )
  )
)

(define-private (decrement-user-tab-count (user principal))
  (let
    (
      (current-settings (unwrap! (map-get? user-settings { user: user }) false))
    )
    (if (> (get total-tabs current-settings) u0)
      (map-set user-settings
        { user: user }
        (merge current-settings { total-tabs: (- (get total-tabs current-settings) u1) })
      )
      false
    )
  )
)

;; Public Functions
(define-public (register-tab (url (string-ascii 256)) (title (string-ascii 128)) (initial-guilt uint))
  (let
    (
      (new-tab-id (+ (var-get tab-counter) u1))
      (user-stats (default-to 
        { guilt-threshold: (var-get global-guilt-threshold), auto-pin-enabled: true, total-tabs: u0, pinned-count: u0 }
        (map-get? user-settings { user: tx-sender })
      ))
    )
    (asserts! (<= initial-guilt u100) err-invalid-guilt-score)
    (asserts! (< (get total-tabs user-stats) (var-get max-tabs-per-user)) err-tab-limit-reached)
    
    (map-set tabs
      { tab-id: new-tab-id }
      {
        owner: tx-sender,
        url: url,
        title: title,
        guilt-score: initial-guilt,
        is-pinned: (should-auto-pin initial-guilt tx-sender),
        created-at: stacks-block-height,
        last-accessed: stacks-block-height,
        pin-reason: "auto"
      }
    )
    
    (map-set user-tab-index
      { user: tx-sender, index: (get total-tabs user-stats) }
      { tab-id: new-tab-id }
    )
    
    (increment-user-tab-count tx-sender)
    (var-set tab-counter new-tab-id)
    
    (ok new-tab-id)
  )
)

(define-public (update-guilt-score (tab-id uint) (new-score uint))
  (let
    (
      (tab (unwrap! (map-get? tabs { tab-id: tab-id }) err-not-found))
    )
    (asserts! (is-tab-owner tab-id tx-sender) err-unauthorized)
    (asserts! (<= new-score u100) err-invalid-guilt-score)
    
    (map-set guilt-history
      { tab-id: tab-id, timestamp: stacks-block-height }
      { guilt-score: (get guilt-score tab) }
    )
    
    (map-set tabs
      { tab-id: tab-id }
      (merge tab { 
        guilt-score: new-score,
        is-pinned: (or (get is-pinned tab) (should-auto-pin new-score tx-sender))
      })
    )
    
    (ok true)
  )
)

(define-public (pin-tab (tab-id uint) (reason (string-ascii 64)))
  (let
    (
      (tab (unwrap! (map-get? tabs { tab-id: tab-id }) err-not-found))
      (user-stats (unwrap! (map-get? user-settings { user: tx-sender }) err-not-found))
    )
    (asserts! (is-tab-owner tab-id tx-sender) err-unauthorized)
    
    (map-set tabs
      { tab-id: tab-id }
      (merge tab { is-pinned: true, pin-reason: reason })
    )
    
    (if (not (get is-pinned tab))
      (map-set user-settings
        { user: tx-sender }
        (merge user-stats { pinned-count: (+ (get pinned-count user-stats) u1) })
      )
      true
    )
    
    (ok true)
  )
)

(define-public (unpin-tab (tab-id uint))
  (let
    (
      (tab (unwrap! (map-get? tabs { tab-id: tab-id }) err-not-found))
      (user-stats (unwrap! (map-get? user-settings { user: tx-sender }) err-not-found))
    )
    (asserts! (is-tab-owner tab-id tx-sender) err-unauthorized)
    
    (map-set tabs
      { tab-id: tab-id }
      (merge tab { is-pinned: false })
    )
    
    (if (get is-pinned tab)
      (map-set user-settings
        { user: tx-sender }
        (merge user-stats { pinned-count: (- (get pinned-count user-stats) u1) })
      )
      true
    )
    
    (ok true)
  )
)

(define-public (access-tab (tab-id uint))
  (let
    (
      (tab (unwrap! (map-get? tabs { tab-id: tab-id }) err-not-found))
      (elapsed (- stacks-block-height (get last-accessed tab)))
      (decay (calculate-guilt-decay elapsed))
      (new-guilt (if (> (get guilt-score tab) decay) (- (get guilt-score tab) decay) u0))
    )
    (asserts! (is-tab-owner tab-id tx-sender) err-unauthorized)
    
    (map-set tabs
      { tab-id: tab-id }
      (merge tab { 
        last-accessed: stacks-block-height,
        guilt-score: new-guilt
      })
    )
    
    (ok new-guilt)
  )
)

(define-public (set-guilt-threshold (new-threshold uint))
  (let
    (
      (current-settings (default-to 
        { guilt-threshold: (var-get global-guilt-threshold), auto-pin-enabled: true, total-tabs: u0, pinned-count: u0 }
        (map-get? user-settings { user: tx-sender })
      ))
    )
    (asserts! (<= new-threshold u100) err-invalid-threshold)
    
    (map-set user-settings
      { user: tx-sender }
      (merge current-settings { guilt-threshold: new-threshold })
    )
    
    (ok true)
  )
)

(define-public (toggle-auto-pin)
  (let
    (
      (current-settings (default-to 
        { guilt-threshold: (var-get global-guilt-threshold), auto-pin-enabled: true, total-tabs: u0, pinned-count: u0 }
        (map-get? user-settings { user: tx-sender })
      ))
    )
    (map-set user-settings
      { user: tx-sender }
      (merge current-settings { auto-pin-enabled: (not (get auto-pin-enabled current-settings)) })
    )
    
    (ok (not (get auto-pin-enabled current-settings)))
  )
)

(define-public (remove-tab (tab-id uint))
  (let
    (
      (tab (unwrap! (map-get? tabs { tab-id: tab-id }) err-not-found))
    )
    (asserts! (is-tab-owner tab-id tx-sender) err-unauthorized)
    
    (map-delete tabs { tab-id: tab-id })
    (decrement-user-tab-count tx-sender)
    
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-tab-info (tab-id uint))
  (ok (map-get? tabs { tab-id: tab-id }))
)

(define-read-only (get-user-settings (user principal))
  (ok (map-get? user-settings { user: user }))
)

(define-read-only (get-tab-guilt-history (tab-id uint) (timestamp uint))
  (ok (map-get? guilt-history { tab-id: tab-id, timestamp: timestamp }))
)

(define-read-only (get-global-threshold)
  (ok (var-get global-guilt-threshold))
)

(define-read-only (get-tab-count)
  (ok (var-get tab-counter))
)

(define-read-only (is-pinned (tab-id uint))
  (match (map-get? tabs { tab-id: tab-id })
    tab (ok (get is-pinned tab))
    err-not-found
  )
)

;; title: guilt-aware-pin-policy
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

