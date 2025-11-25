;; Blacksmith Project Coordinator Contract
;; Manages custom orders, fabrication progress, material sourcing, technique documentation, and deliveries

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-params (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-approved (err u104))
(define-constant err-not-approved (err u105))
(define-constant err-invalid-status (err u106))

;; Data Variables
(define-data-var commission-nonce uint u0)
(define-data-var stage-nonce uint u0)
(define-data-var material-nonce uint u0)
(define-data-var technique-nonce uint u0)
(define-data-var delivery-nonce uint u0)

;; Data Maps

;; Commission Orders
(define-map commissions
  { commission-id: uint }
  {
    blacksmith: principal,
    client: principal,
    description: (string-ascii 300),
    specifications: (string-ascii 500),
    quoted-price: uint,
    actual-price: uint,
    estimated-days: uint,
    created-at: uint,
    status: (string-ascii 20), ;; "pending", "approved", "in-progress", "completed", "delivered", "cancelled"
    client-approved: bool,
    blacksmith-approved: bool
  }
)

;; Project Stages
(define-map project-stages
  { stage-id: uint }
  {
    commission-id: uint,
    stage-name: (string-ascii 50), ;; "design", "material-prep", "forging", "finishing", "quality-check"
    start-time: uint,
    end-time: uint,
    status: (string-ascii 20), ;; "not-started", "in-progress", "completed"
    notes: (string-ascii 300),
    recorded-by: principal
  }
)

;; Stage index per commission
(define-map commission-stage-index
  { commission-id: uint, stage-index: uint }
  { stage-id: uint }
)

(define-map commission-stage-count
  { commission-id: uint }
  { count: uint }
)

;; Material Records
(define-map materials
  { material-id: uint }
  {
    commission-id: uint,
    material-type: (string-ascii 100),
    quantity: uint,
    unit: (string-ascii 20), ;; "kg", "lbs", "feet", "pieces"
    cost: uint, ;; in cents or smallest currency unit
    supplier: (string-ascii 100),
    ordered-date: uint,
    received-date: uint,
    status: (string-ascii 20), ;; "ordered", "received", "used"
    recorded-by: principal
  }
)

;; Material index per commission
(define-map commission-material-index
  { commission-id: uint, material-index: uint }
  { material-id: uint }
)

(define-map commission-material-count
  { commission-id: uint }
  { count: uint }
)

;; Technique Documentation
(define-map techniques
  { technique-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50), ;; "forging", "heat-treatment", "finishing", "welding"
    tools-required: (string-ascii 200),
    temperature-range: (string-ascii 50),
    time-required: uint,
    difficulty-level: (string-ascii 20), ;; "beginner", "intermediate", "advanced", "master"
    documented-by: principal,
    created-at: uint,
    public: bool
  }
)

;; Technique usage in commissions
(define-map commission-techniques
  { commission-id: uint, technique-id: uint }
  { used: bool, notes: (string-ascii 200) }
)

;; Delivery Records
(define-map deliveries
  { delivery-id: uint }
  {
    commission-id: uint,
    scheduled-date: uint,
    actual-date: uint,
    delivery-method: (string-ascii 50), ;; "pickup", "courier", "freight", "hand-delivery"
    tracking-info: (string-ascii 100),
    delivery-address: (string-ascii 200),
    completed: bool,
    client-signature: bool,
    notes: (string-ascii 200)
  }
)

;; Blacksmith authorization
(define-map authorized-blacksmiths
  { blacksmith: principal }
  { authorized: bool, rating: uint }
)

;; Client commission history
(define-map client-commissions
  { client: principal, commission-index: uint }
  { commission-id: uint }
)

(define-map client-commission-count
  { client: principal }
  { count: uint }
)

;; Private Functions

(define-private (is-blacksmith (caller principal))
  (default-to false (get authorized (map-get? authorized-blacksmiths { blacksmith: caller })))
)

(define-private (is-commission-participant (commission-id uint) (caller principal))
  (let
    (
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) false))
    )
    (or
      (is-eq caller (get blacksmith commission-data))
      (is-eq caller (get client commission-data))
    )
  )
)

(define-private (is-commission-blacksmith (commission-id uint) (caller principal))
  (let
    (
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) false))
    )
    (is-eq caller (get blacksmith commission-data))
  )
)

;; Public Functions

;; Blacksmith Management

(define-public (register-blacksmith (blacksmith principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-blacksmiths
      { blacksmith: blacksmith }
      { authorized: true, rating: u0 }
    ))
  )
)

;; Commission Management

(define-public (submit-commission
  (client principal)
  (description (string-ascii 300))
  (specifications (string-ascii 500))
  (quoted-price uint)
  (estimated-days uint))
  (let
    (
      (new-commission-id (+ (var-get commission-nonce) u1))
      (client-count (default-to u0 (get count (map-get? client-commission-count { client: client }))))
    )
    (asserts! (is-blacksmith tx-sender) err-unauthorized)
    (asserts! (and (> quoted-price u0) (> estimated-days u0)) err-invalid-params)
    (map-set commissions
      { commission-id: new-commission-id }
      {
        blacksmith: tx-sender,
        client: client,
        description: description,
        specifications: specifications,
        quoted-price: quoted-price,
        actual-price: quoted-price,
        estimated-days: estimated-days,
        created-at: block-height,
        status: "pending",
        client-approved: false,
        blacksmith-approved: true
      }
    )
    (map-set client-commissions
      { client: client, commission-index: client-count }
      { commission-id: new-commission-id }
    )
    (map-set client-commission-count
      { client: client }
      { count: (+ client-count u1) }
    )
    (map-set commission-stage-count
      { commission-id: new-commission-id }
      { count: u0 }
    )
    (map-set commission-material-count
      { commission-id: new-commission-id }
      { count: u0 }
    )
    (var-set commission-nonce new-commission-id)
    (ok new-commission-id)
  )
)

(define-public (approve-commission (commission-id uint))
  (let
    (
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
    )
    (asserts! (is-commission-participant commission-id tx-sender) err-unauthorized)
    (asserts! (is-eq (get status commission-data) "pending") err-invalid-status)
    (if (is-eq tx-sender (get client commission-data))
      (ok (map-set commissions
        { commission-id: commission-id }
        (merge commission-data { 
          client-approved: true,
          status: (if (get blacksmith-approved commission-data) "approved" "pending")
        })
      ))
      (ok (map-set commissions
        { commission-id: commission-id }
        (merge commission-data { 
          blacksmith-approved: true,
          status: (if (get client-approved commission-data) "approved" "pending")
        })
      ))
    )
  )
)

(define-public (start-commission (commission-id uint))
  (let
    (
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
    )
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (asserts! (is-eq (get status commission-data) "approved") err-not-approved)
    (ok (map-set commissions
      { commission-id: commission-id }
      (merge commission-data { status: "in-progress" })
    ))
  )
)

(define-public (update-commission-price (commission-id uint) (new-price uint))
  (let
    (
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
    )
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (asserts! (> new-price u0) err-invalid-params)
    (ok (map-set commissions
      { commission-id: commission-id }
      (merge commission-data { actual-price: new-price })
    ))
  )
)

;; Project Stage Management

(define-public (add-project-stage
  (commission-id uint)
  (stage-name (string-ascii 50))
  (notes (string-ascii 300)))
  (let
    (
      (new-stage-id (+ (var-get stage-nonce) u1))
      (stage-count (default-to u0 (get count (map-get? commission-stage-count { commission-id: commission-id }))))
    )
    (asserts! (is-some (map-get? commissions { commission-id: commission-id })) err-not-found)
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (map-set project-stages
      { stage-id: new-stage-id }
      {
        commission-id: commission-id,
        stage-name: stage-name,
        start-time: block-height,
        end-time: u0,
        status: "in-progress",
        notes: notes,
        recorded-by: tx-sender
      }
    )
    (map-set commission-stage-index
      { commission-id: commission-id, stage-index: stage-count }
      { stage-id: new-stage-id }
    )
    (map-set commission-stage-count
      { commission-id: commission-id }
      { count: (+ stage-count u1) }
    )
    (var-set stage-nonce new-stage-id)
    (ok new-stage-id)
  )
)

(define-public (complete-project-stage (stage-id uint))
  (let
    (
      (stage-data (unwrap! (map-get? project-stages { stage-id: stage-id }) err-not-found))
      (commission-id (get commission-id stage-data))
    )
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (ok (map-set project-stages
      { stage-id: stage-id }
      (merge stage-data {
        end-time: block-height,
        status: "completed"
      })
    ))
  )
)

;; Material Management

(define-public (add-material-record
  (commission-id uint)
  (material-type (string-ascii 100))
  (quantity uint)
  (unit (string-ascii 20))
  (cost uint)
  (supplier (string-ascii 100)))
  (let
    (
      (new-material-id (+ (var-get material-nonce) u1))
      (material-count (default-to u0 (get count (map-get? commission-material-count { commission-id: commission-id }))))
    )
    (asserts! (is-some (map-get? commissions { commission-id: commission-id })) err-not-found)
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-params)
    (map-set materials
      { material-id: new-material-id }
      {
        commission-id: commission-id,
        material-type: material-type,
        quantity: quantity,
        unit: unit,
        cost: cost,
        supplier: supplier,
        ordered-date: block-height,
        received-date: u0,
        status: "ordered",
        recorded-by: tx-sender
      }
    )
    (map-set commission-material-index
      { commission-id: commission-id, material-index: material-count }
      { material-id: new-material-id }
    )
    (map-set commission-material-count
      { commission-id: commission-id }
      { count: (+ material-count u1) }
    )
    (var-set material-nonce new-material-id)
    (ok new-material-id)
  )
)

(define-public (update-material-status (material-id uint) (new-status (string-ascii 20)))
  (let
    (
      (material-data (unwrap! (map-get? materials { material-id: material-id }) err-not-found))
      (commission-id (get commission-id material-data))
    )
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (ok (map-set materials
      { material-id: material-id }
      (merge material-data {
        status: new-status,
        received-date: (if (is-eq new-status "received") block-height (get received-date material-data))
      })
    ))
  )
)

;; Technique Documentation

(define-public (document-technique
  (name (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))
  (tools-required (string-ascii 200))
  (temperature-range (string-ascii 50))
  (time-required uint)
  (difficulty-level (string-ascii 20))
  (public bool))
  (let
    (
      (new-technique-id (+ (var-get technique-nonce) u1))
    )
    (asserts! (is-blacksmith tx-sender) err-unauthorized)
    (map-set techniques
      { technique-id: new-technique-id }
      {
        name: name,
        description: description,
        category: category,
        tools-required: tools-required,
        temperature-range: temperature-range,
        time-required: time-required,
        difficulty-level: difficulty-level,
        documented-by: tx-sender,
        created-at: block-height,
        public: public
      }
    )
    (var-set technique-nonce new-technique-id)
    (ok new-technique-id)
  )
)

(define-public (apply-technique-to-commission
  (commission-id uint)
  (technique-id uint)
  (notes (string-ascii 200)))
  (begin
    (asserts! (is-some (map-get? commissions { commission-id: commission-id })) err-not-found)
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (ok (map-set commission-techniques
      { commission-id: commission-id, technique-id: technique-id }
      { used: true, notes: notes }
    ))
  )
)

;; Delivery Management

(define-public (schedule-delivery
  (commission-id uint)
  (scheduled-date uint)
  (delivery-method (string-ascii 50))
  (delivery-address (string-ascii 200)))
  (let
    (
      (new-delivery-id (+ (var-get delivery-nonce) u1))
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
    )
    (asserts! (is-commission-blacksmith commission-id tx-sender) err-unauthorized)
    (map-set deliveries
      { delivery-id: new-delivery-id }
      {
        commission-id: commission-id,
        scheduled-date: scheduled-date,
        actual-date: u0,
        delivery-method: delivery-method,
        tracking-info: "",
        delivery-address: delivery-address,
        completed: false,
        client-signature: false,
        notes: ""
      }
    )
    (map-set commissions
      { commission-id: commission-id }
      (merge commission-data { status: "completed" })
    )
    (var-set delivery-nonce new-delivery-id)
    (ok new-delivery-id)
  )
)

(define-public (complete-delivery (delivery-id uint))
  (let
    (
      (delivery-data (unwrap! (map-get? deliveries { delivery-id: delivery-id }) err-not-found))
      (commission-id (get commission-id delivery-data))
      (commission-data (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
    )
    (asserts! (is-commission-participant commission-id tx-sender) err-unauthorized)
    (map-set deliveries
      { delivery-id: delivery-id }
      (merge delivery-data {
        completed: true,
        actual-date: block-height,
        client-signature: (if (is-eq tx-sender (get client commission-data)) true (get client-signature delivery-data))
      })
    )
    (ok (map-set commissions
      { commission-id: commission-id }
      (merge commission-data { status: "delivered" })
    ))
  )
)

;; Read-Only Functions

(define-read-only (get-commission (commission-id uint))
  (ok (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
)

(define-read-only (get-project-stage (stage-id uint))
  (ok (unwrap! (map-get? project-stages { stage-id: stage-id }) err-not-found))
)

(define-read-only (get-commission-stage-by-index (commission-id uint) (stage-index uint))
  (let
    (
      (index-data (unwrap! (map-get? commission-stage-index { commission-id: commission-id, stage-index: stage-index }) err-not-found))
      (stage-id (get stage-id index-data))
    )
    (ok (unwrap! (map-get? project-stages { stage-id: stage-id }) err-not-found))
  )
)

(define-read-only (get-commission-stage-count (commission-id uint))
  (ok (default-to u0 (get count (map-get? commission-stage-count { commission-id: commission-id }))))
)

(define-read-only (get-material (material-id uint))
  (ok (unwrap! (map-get? materials { material-id: material-id }) err-not-found))
)

(define-read-only (get-commission-material-by-index (commission-id uint) (material-index uint))
  (let
    (
      (index-data (unwrap! (map-get? commission-material-index { commission-id: commission-id, material-index: material-index }) err-not-found))
      (material-id (get material-id index-data))
    )
    (ok (unwrap! (map-get? materials { material-id: material-id }) err-not-found))
  )
)

(define-read-only (get-commission-material-count (commission-id uint))
  (ok (default-to u0 (get count (map-get? commission-material-count { commission-id: commission-id }))))
)

(define-read-only (get-technique (technique-id uint))
  (ok (unwrap! (map-get? techniques { technique-id: technique-id }) err-not-found))
)

(define-read-only (get-commission-technique (commission-id uint) (technique-id uint))
  (ok (map-get? commission-techniques { commission-id: commission-id, technique-id: technique-id }))
)

(define-read-only (get-delivery (delivery-id uint))
  (ok (unwrap! (map-get? deliveries { delivery-id: delivery-id }) err-not-found))
)

(define-read-only (get-client-commission-by-index (client principal) (commission-index uint))
  (let
    (
      (index-data (unwrap! (map-get? client-commissions { client: client, commission-index: commission-index }) err-not-found))
      (commission-id (get commission-id index-data))
    )
    (ok (unwrap! (map-get? commissions { commission-id: commission-id }) err-not-found))
  )
)

(define-read-only (get-client-commission-count (client principal))
  (ok (default-to u0 (get count (map-get? client-commission-count { client: client }))))
)

(define-read-only (is-authorized-blacksmith (blacksmith principal))
  (ok (default-to false (get authorized (map-get? authorized-blacksmiths { blacksmith: blacksmith }))))
)

(define-read-only (get-commission-nonce)
  (ok (var-get commission-nonce))
)

(define-read-only (get-technique-nonce)
  (ok (var-get technique-nonce))
)


;; title: blacksmith-project-coordinator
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

