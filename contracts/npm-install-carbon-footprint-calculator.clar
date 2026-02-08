;; npm-install-carbon-footprint-calculator
;; Estimates environmental impact of npm installations by tracking package counts,
;; sizes, and calculating carbon footprint metrics for development activities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-input (err u101))
(define-constant err-installation-not-found (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-exists (err u104))

;; Carbon calculation constants (in grams of CO2)
(define-constant carbon-per-mb u50)  ;; 50g CO2 per MB
(define-constant base-install-carbon u100)  ;; 100g base CO2 per installation
(define-constant energy-factor u2)  ;; Multiplier for energy consumption

;; Data Variables
(define-data-var total-installations uint u0)
(define-data-var total-carbon-footprint uint u0)
(define-data-var total-packages-installed uint u0)
(define-data-var installation-counter uint u0)

;; Data Maps

;; Stores individual installation records
(define-map installations
  { installation-id: uint }
  {
    developer: principal,
    package-count: uint,
    total-size-mb: uint,
    carbon-footprint: uint,
    project-name: (string-ascii 100),
    stacks-block-height: uint,
    timestamp: uint
  }
)

;; Tracks developer-specific metrics
(define-map developer-stats
  { developer: principal }
  {
    total-installations: uint,
    total-packages: uint,
    total-carbon: uint,
    last-installation-id: uint,
    registration-block: uint
  }
)

;; Monthly aggregated data
(define-map monthly-metrics
  { year: uint, month: uint }
  {
    installations: uint,
    total-carbon: uint,
    total-packages: uint,
    unique-developers: uint
  }
)

;; Project-specific tracking
(define-map project-metrics
  { project-name: (string-ascii 100), developer: principal }
  {
    installation-count: uint,
    total-carbon: uint,
    last-update: uint
  }
)

;; Developer registry for unique count
(define-map developer-registry
  { developer: principal }
  { registered: bool }
)

;; Private Functions

;; Calculate carbon footprint based on package count and size
(define-private (calculate-carbon-footprint (package-count uint) (size-mb uint))
  (let
    (
      (size-carbon (* size-mb carbon-per-mb))
      (package-carbon (* package-count u10))
      (energy-carbon (* (+ size-carbon package-carbon) energy-factor))
    )
    (+ base-install-carbon energy-carbon)
  )
)

;; Get current month and year (simplified)
(define-private (get-current-month)
  (/ (mod stacks-block-height u52560) u4380)  ;; Approximate month calculation
)

(define-private (get-current-year)
  (/ stacks-block-height u52560)  ;; Approximate year calculation (assuming ~10 min blocks)
)

;; Update monthly metrics
(define-private (update-monthly-metrics (carbon uint) (packages uint) (is-new-developer bool))
  (let
    (
      (year (get-current-year))
      (month (get-current-month))
      (current-metrics (default-to
        { installations: u0, total-carbon: u0, total-packages: u0, unique-developers: u0 }
        (map-get? monthly-metrics { year: year, month: month })
      ))
      (new-developers (if is-new-developer
        (+ (get unique-developers current-metrics) u1)
        (get unique-developers current-metrics)
      ))
    )
    (map-set monthly-metrics
      { year: year, month: month }
      {
        installations: (+ (get installations current-metrics) u1),
        total-carbon: (+ (get total-carbon current-metrics) carbon),
        total-packages: (+ (get total-packages current-metrics) packages),
        unique-developers: new-developers
      }
    )
  )
)

;; Public Functions

;; Record a new npm installation
(define-public (record-installation (package-count uint) (size-mb uint) (project-name (string-ascii 100)))
  (let
    (
      (developer tx-sender)
      (installation-id (+ (var-get installation-counter) u1))
      (carbon (calculate-carbon-footprint package-count size-mb))
      (current-stats (default-to
        { total-installations: u0, total-packages: u0, total-carbon: u0, last-installation-id: u0, registration-block: stacks-block-height }
        (map-get? developer-stats { developer: developer })
      ))
      (is-new-developer (is-none (map-get? developer-registry { developer: developer })))
    )
    ;; Input validation
    (asserts! (and (> package-count u0) (> size-mb u0)) err-invalid-input)
    
    ;; Store installation record
    (map-set installations
      { installation-id: installation-id }
      {
        developer: developer,
        package-count: package-count,
        total-size-mb: size-mb,
        carbon-footprint: carbon,
        project-name: project-name,
        stacks-block-height: stacks-block-height,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update developer stats
    (map-set developer-stats
      { developer: developer }
      {
        total-installations: (+ (get total-installations current-stats) u1),
        total-packages: (+ (get total-packages current-stats) package-count),
        total-carbon: (+ (get total-carbon current-stats) carbon),
        last-installation-id: installation-id,
        registration-block: (get registration-block current-stats)
      }
    )
    
    ;; Register developer if new
    (if is-new-developer
      (map-set developer-registry { developer: developer } { registered: true })
      true
    )
    
    ;; Update project metrics
    (let
      (
        (project-stats (default-to
          { installation-count: u0, total-carbon: u0, last-update: u0 }
          (map-get? project-metrics { project-name: project-name, developer: developer })
        ))
      )
      (map-set project-metrics
        { project-name: project-name, developer: developer }
        {
          installation-count: (+ (get installation-count project-stats) u1),
          total-carbon: (+ (get total-carbon project-stats) carbon),
          last-update: stacks-block-height
        }
      )
    )
    
    ;; Update global stats
    (var-set installation-counter installation-id)
    (var-set total-installations (+ (var-get total-installations) u1))
    (var-set total-carbon-footprint (+ (var-get total-carbon-footprint) carbon))
    (var-set total-packages-installed (+ (var-get total-packages-installed) package-count))
    
    ;; Update monthly metrics
    (update-monthly-metrics carbon package-count is-new-developer)
    
    (ok installation-id)
  )
)

;; Get installation details by ID
(define-read-only (get-installation (installation-id uint))
  (ok (map-get? installations { installation-id: installation-id }))
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-stats { developer: developer }))
)

;; Get project metrics
(define-read-only (get-project-metrics (project-name (string-ascii 100)) (developer principal))
  (ok (map-get? project-metrics { project-name: project-name, developer: developer }))
)

;; Get monthly metrics
(define-read-only (get-monthly-metrics (year uint) (month uint))
  (ok (map-get? monthly-metrics { year: year, month: month }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-installations: (var-get total-installations),
    total-carbon-footprint: (var-get total-carbon-footprint),
    total-packages-installed: (var-get total-packages-installed),
    current-installation-id: (var-get installation-counter)
  })
)

;; Calculate average carbon per installation
(define-read-only (get-average-carbon-per-installation)
  (let
    (
      (total-installs (var-get total-installations))
      (total-carbon (var-get total-carbon-footprint))
    )
    (if (> total-installs u0)
      (ok (/ total-carbon total-installs))
      (ok u0)
    )
  )
)

;; Get carbon footprint estimate for planned installation
(define-read-only (estimate-carbon-footprint (package-count uint) (size-mb uint))
  (ok (calculate-carbon-footprint package-count size-mb))
)


