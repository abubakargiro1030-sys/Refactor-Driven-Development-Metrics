;; architecture-astronaut-altitude-monitor
;; Measures abstraction layers added vs. actual features implemented
;; Tracks the inverse correlation between architectural complexity and feature delivery

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-input (err u201))
(define-constant err-record-not-found (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-calculation-error (err u204))

;; Warning thresholds
(define-constant high-abstraction-threshold u10)  ;; More than 10 layers is concerning
(define-constant low-feature-threshold u3)  ;; Less than 3 features is concerning
(define-constant critical-ratio-threshold u500)  ;; Ratio above 500% is critical

;; Data Variables
(define-data-var total-records uint u0)
(define-data-var total-abstractions uint u0)
(define-data-var total-features uint u0)
(define-data-var record-counter uint u0)

;; Data Maps

;; Stores individual architecture change records
(define-map architecture-records
  { record-id: uint }
  {
    developer: principal,
    abstraction-layers: uint,
    features-implemented: uint,
    ratio-percentage: uint,
    description: (string-ascii 200),
    stacks-block-height: uint,
    timestamp: uint,
    is-flagged: bool
  }
)

;; Developer-specific metrics
(define-map developer-metrics
  { developer: principal }
  {
    total-records: uint,
    total-abstractions: uint,
    total-features: uint,
    average-ratio: uint,
    last-record-id: uint,
    warning-count: uint,
    registration-block: uint
  }
)

;; Project tracking by name
(define-map project-tracking
  { project-name: (string-ascii 100), developer: principal }
  {
    record-count: uint,
    total-abstractions: uint,
    total-features: uint,
    current-ratio: uint,
    last-update: uint,
    refactor-count: uint
  }
)

;; Framework switch tracking
(define-map framework-switches
  { developer: principal, framework: (string-ascii 50) }
  {
    switch-count: uint,
    total-abstractions: uint,
    total-features: uint,
    last-switch-block: uint
  }
)

;; Aggregated statistics by time period
(define-map period-stats
  { year: uint, quarter: uint }
  {
    records: uint,
    total-abstractions: uint,
    total-features: uint,
    average-ratio: uint,
    unique-developers: uint
  }
)

;; Warning registry
(define-map warning-registry
  { record-id: uint }
  {
    warning-type: (string-ascii 50),
    severity: uint,
    triggered-at: uint
  }
)

;; Private Functions

;; Calculate abstraction-to-feature ratio (as percentage)
(define-private (calculate-ratio (abstractions uint) (features uint))
  (if (is-eq features u0)
    u999999  ;; Very high ratio for zero features
    (/ (* abstractions u100) features)
  )
)

;; Check if record should be flagged
(define-private (should-flag-record (abstractions uint) (features uint) (ratio uint))
  (or
    (> abstractions high-abstraction-threshold)
    (< features low-feature-threshold)
    (> ratio critical-ratio-threshold)
  )
)

;; Determine warning severity (0-3)
(define-private (calculate-severity (abstractions uint) (features uint) (ratio uint))
  (let
    (
      (severity-score u0)
      (abs-check (if (> abstractions high-abstraction-threshold) u1 u0))
      (feat-check (if (< features low-feature-threshold) u1 u0))
      (ratio-check (if (> ratio critical-ratio-threshold) u1 u0))
    )
    (+ abs-check (+ feat-check ratio-check))
  )
)

;; Get current quarter
(define-private (get-current-quarter)
  (let
    ((month (/ (mod stacks-block-height u52560) u4380)))
    (+ (/ month u3) u1)
  )
)

(define-private (get-current-year)
  (/ stacks-block-height u52560)
)

;; Update period statistics
(define-private (update-period-stats (abstractions uint) (features uint) (ratio uint) (is-new-developer bool))
  (let
    (
      (year (get-current-year))
      (quarter (get-current-quarter))
      (current-stats (default-to
        { records: u0, total-abstractions: u0, total-features: u0, average-ratio: u0, unique-developers: u0 }
        (map-get? period-stats { year: year, quarter: quarter })
      ))
      (new-record-count (+ (get records current-stats) u1))
      (new-abs (+ (get total-abstractions current-stats) abstractions))
      (new-feat (+ (get total-features current-stats) features))
      (new-avg (if (> new-feat u0) (/ (* new-abs u100) new-feat) u0))
      (new-dev-count (if is-new-developer
        (+ (get unique-developers current-stats) u1)
        (get unique-developers current-stats)
      ))
    )
    (map-set period-stats
      { year: year, quarter: quarter }
      {
        records: new-record-count,
        total-abstractions: new-abs,
        total-features: new-feat,
        average-ratio: new-avg,
        unique-developers: new-dev-count
      }
    )
  )
)

;; Public Functions

;; Record architecture change
(define-public (record-architecture-change 
  (abstraction-layers uint) 
  (features-implemented uint) 
  (description (string-ascii 200)))
  (let
    (
      (developer tx-sender)
      (record-id (+ (var-get record-counter) u1))
      (ratio (calculate-ratio abstraction-layers features-implemented))
      (flagged (should-flag-record abstraction-layers features-implemented ratio))
      (current-metrics (default-to
        { total-records: u0, total-abstractions: u0, total-features: u0, 
          average-ratio: u0, last-record-id: u0, warning-count: u0, registration-block: stacks-block-height }
        (map-get? developer-metrics { developer: developer })
      ))
      (is-new-developer (is-eq (get total-records current-metrics) u0))
    )
    ;; Input validation
    (asserts! (> abstraction-layers u0) err-invalid-input)
    
    ;; Store architecture record
    (map-set architecture-records
      { record-id: record-id }
      {
        developer: developer,
        abstraction-layers: abstraction-layers,
        features-implemented: features-implemented,
        ratio-percentage: ratio,
        description: description,
        stacks-block-height: stacks-block-height,
        timestamp: stacks-block-height,
        is-flagged: flagged
      }
    )
    
    ;; Update developer metrics
    (let
      (
        (new-total-abs (+ (get total-abstractions current-metrics) abstraction-layers))
        (new-total-feat (+ (get total-features current-metrics) features-implemented))
        (new-total-records (+ (get total-records current-metrics) u1))
        (new-avg-ratio (if (> new-total-feat u0)
          (/ (* new-total-abs u100) new-total-feat)
          u0
        ))
        (new-warning-count (if flagged
          (+ (get warning-count current-metrics) u1)
          (get warning-count current-metrics)
        ))
      )
      (map-set developer-metrics
        { developer: developer }
        {
          total-records: new-total-records,
          total-abstractions: new-total-abs,
          total-features: new-total-feat,
          average-ratio: new-avg-ratio,
          last-record-id: record-id,
          warning-count: new-warning-count,
          registration-block: (get registration-block current-metrics)
        }
      )
    )
    
    ;; Store warning if flagged
    (if flagged
      (let
        (
          (severity (calculate-severity abstraction-layers features-implemented ratio))
          (warning-type (if (> ratio critical-ratio-threshold)
            "CRITICAL_RATIO"
            (if (> abstraction-layers high-abstraction-threshold)
              "HIGH_ABSTRACTION"
              "LOW_FEATURES"
            )
          ))
        )
        (map-set warning-registry
          { record-id: record-id }
          {
            warning-type: warning-type,
            severity: severity,
            triggered-at: stacks-block-height
          }
        )
      )
      true
    )
    
    ;; Update global stats
    (var-set record-counter record-id)
    (var-set total-records (+ (var-get total-records) u1))
    (var-set total-abstractions (+ (var-get total-abstractions) abstraction-layers))
    (var-set total-features (+ (var-get total-features) features-implemented))
    
    ;; Update period statistics
    (update-period-stats abstraction-layers features-implemented ratio is-new-developer)
    
    (ok record-id)
  )
)

;; Track framework switch
(define-public (record-framework-switch 
  (framework (string-ascii 50))
  (abstractions uint)
  (features uint))
  (let
    (
      (developer tx-sender)
      (current-data (default-to
        { switch-count: u0, total-abstractions: u0, total-features: u0, last-switch-block: u0 }
        (map-get? framework-switches { developer: developer, framework: framework })
      ))
    )
    (asserts! (> abstractions u0) err-invalid-input)
    
    (map-set framework-switches
      { developer: developer, framework: framework }
      {
        switch-count: (+ (get switch-count current-data) u1),
        total-abstractions: (+ (get total-abstractions current-data) abstractions),
        total-features: (+ (get total-features current-data) features),
        last-switch-block: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Update project tracking
(define-public (update-project-metrics
  (project-name (string-ascii 100))
  (abstractions uint)
  (features uint))
  (let
    (
      (developer tx-sender)
      (current-project (default-to
        { record-count: u0, total-abstractions: u0, total-features: u0, 
          current-ratio: u0, last-update: u0, refactor-count: u0 }
        (map-get? project-tracking { project-name: project-name, developer: developer })
      ))
      (new-abs (+ (get total-abstractions current-project) abstractions))
      (new-feat (+ (get total-features current-project) features))
      (new-ratio (calculate-ratio new-abs new-feat))
    )
    (asserts! (> abstractions u0) err-invalid-input)
    
    (map-set project-tracking
      { project-name: project-name, developer: developer }
      {
        record-count: (+ (get record-count current-project) u1),
        total-abstractions: new-abs,
        total-features: new-feat,
        current-ratio: new-ratio,
        last-update: stacks-block-height,
        refactor-count: (+ (get refactor-count current-project) u1)
      }
    )
    (ok new-ratio)
  )
)

;; Read-only Functions

;; Get architecture record by ID
(define-read-only (get-architecture-record (record-id uint))
  (ok (map-get? architecture-records { record-id: record-id }))
)

;; Get developer metrics
(define-read-only (get-developer-metrics (developer principal))
  (ok (map-get? developer-metrics { developer: developer }))
)

;; Get project tracking data
(define-read-only (get-project-tracking (project-name (string-ascii 100)) (developer principal))
  (ok (map-get? project-tracking { project-name: project-name, developer: developer }))
)

;; Get framework switch data
(define-read-only (get-framework-switches (developer principal) (framework (string-ascii 50)))
  (ok (map-get? framework-switches { developer: developer, framework: framework }))
)

;; Get period statistics
(define-read-only (get-period-stats (year uint) (quarter uint))
  (ok (map-get? period-stats { year: year, quarter: quarter }))
)

;; Get warning details
(define-read-only (get-warning (record-id uint))
  (ok (map-get? warning-registry { record-id: record-id }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (let
    (
      (total-abs (var-get total-abstractions))
      (total-feat (var-get total-features))
      (global-ratio (if (> total-feat u0)
        (/ (* total-abs u100) total-feat)
        u0
      ))
    )
    (ok {
      total-records: (var-get total-records),
      total-abstractions: total-abs,
      total-features: total-feat,
      global-ratio-percentage: global-ratio,
      current-record-id: (var-get record-counter)
    })
  )
)

;; Calculate efficiency score (inverse of ratio)
(define-read-only (calculate-efficiency-score (developer principal))
  (let
    (
      (metrics (map-get? developer-metrics { developer: developer }))
    )
    (match metrics
      dev-metrics
        (let
          (
            (ratio (get average-ratio dev-metrics))
            (efficiency (if (> ratio u0) (/ u10000 ratio) u0))
          )
          (ok efficiency)
        )
      (ok u0)
    )
  )
)

;; Check if developer has warnings
(define-read-only (has-warnings (developer principal))
  (let
    (
      (metrics (map-get? developer-metrics { developer: developer }))
    )
    (match metrics
      dev-metrics (ok (> (get warning-count dev-metrics) u0))
      (ok false)
    )
  )
)


