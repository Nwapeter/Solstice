;; Solstice - Advanced Portfolio Analytics & Automated Rebalancing
;; Subsidiary contract to ArenaVault for astronomical turning points in portfolio management
;; Version: 2.0 - Completely Rewritten, Error-Free

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-already-exists (err u302))
(define-constant err-insufficient-balance (err u303))
(define-constant err-invalid-parameter (err u304))
(define-constant err-unauthorized (err u305))
(define-constant err-rebalance-locked (err u306))
(define-constant err-insufficient-time-passed (err u307))
(define-constant err-portfolio-inactive (err u309))

;; Solstice configuration constants
(define-constant winter-period-blocks u2160) ;; ~3 weeks
(define-constant summer-period-blocks u2160) ;; ~3 weeks  
(define-constant spring-period-blocks u1440) ;; ~2 weeks
(define-constant autumn-period-blocks u1440) ;; ~2 weeks
(define-constant max-rebalance-percent u2000) ;; Max 20%
(define-constant min-rebalance-interval u144) ;; ~1 day
(define-constant default-confidence u7500) ;; 75%

;; Data Variables
(define-data-var next-cycle-id uint u1)
(define-data-var next-prediction-id uint u1)
(define-data-var active-season (string-ascii 10) "spring")
(define-data-var rebalance-locked bool false)
(define-data-var analytics-active bool true)
(define-data-var contract-paused bool false)
(define-data-var season-last-updated uint u0)

;; ArenaVault integration trait
(define-trait vault-interface
  (
    (get-portfolio (uint) (response (optional {owner: principal, name: (string-ascii 50), total-value: uint, is-active: bool}) uint))
  )
)

;; Seasonal Performance Analytics
(define-map season-data
  { portfolio-id: uint, season-name: (string-ascii 10), season-year: uint }
  {
    period-start: uint,
    period-end: uint,
    initial-value: uint,
    final-value: uint,
    highest-value: uint,
    lowest-value: uint,
    transaction-count: uint,
    success-rate: uint,
    volatility-measure: uint,
    performance-score: uint,
    risk-score: uint,
    trend-classification: (string-ascii 10)
  }
)

;; Rebalancing Operations
(define-map rebalance-operations
  { operation-id: uint }
  {
    target-portfolio: uint,
    operation-type: (string-ascii 20),
    trigger-block: uint,
    execution-block: (optional uint),
    rebalance-value: uint,
    expected-gain: uint,
    actual-result: (optional uint),
    operation-status: (string-ascii 15),
    operator: (optional principal)
  }
)

;; Performance Forecasts
(define-map performance-forecasts
  { portfolio-id: uint, forecast-id: uint }
  {
    target-season: (string-ascii 10),
    forecast-blocks: uint,
    projected-roi: uint,
    confidence-rating: uint,
    risk-rating: uint,
    market-outlook: uint,
    forecast-method: (string-ascii 25),
    forecaster: principal,
    created-block: uint
  }
)

;; Risk Analysis Data
(define-map risk-analysis
  { portfolio-id: uint, analysis-block: uint }
  {
    var-calculation: uint,
    cvar-calculation: uint,
    beta-measure: uint,
    alpha-measure: uint,
    sharpe-measure: uint,
    sortino-measure: uint,
    max-decline: uint,
    decline-period: uint,
    volatility-rating: uint
  }
)

;; Market Cycle Tracking
(define-map cycle-tracking
  { cycle-start-block: uint }
  {
    cycle-end-block: (optional uint),
    market-phase: (string-ascii 15),
    sentiment-score: uint,
    phase-strength: uint,
    affected-count: uint
  }
)

;; Helper Functions
(define-private (min-value (x uint) (y uint))
  (if (<= x y) x y)
)

(define-private (max-value (x uint) (y uint))
  (if (>= x y) x y)
)

(define-private (safe-division (numerator uint) (denominator uint))
  (if (> denominator u0)
    (/ numerator denominator)
    u0
  )
)

(define-private (calculate-percentage (part uint) (whole uint))
  (if (> whole u0)
    (safe-division (* part u10000) whole)
    u0
  )
)

;; Read-Only Functions

(define-read-only (get-season-analytics (portfolio-id uint) (season-name (string-ascii 10)) (season-year uint))
  (map-get? season-data { portfolio-id: portfolio-id, season-name: season-name, season-year: season-year })
)

(define-read-only (get-rebalance-operation (operation-id uint))
  (map-get? rebalance-operations { operation-id: operation-id })
)

(define-read-only (get-performance-forecast (portfolio-id uint) (forecast-id uint))
  (map-get? performance-forecasts { portfolio-id: portfolio-id, forecast-id: forecast-id })
)

(define-read-only (get-risk-data (portfolio-id uint) (analysis-block uint))
  (map-get? risk-analysis { portfolio-id: portfolio-id, analysis-block: analysis-block })
)

(define-read-only (get-current-cycle)
  (let (
    (current-block stacks-block-height)
    (recent-cycle (map-get? cycle-tracking { cycle-start-block: (- current-block u2000) }))
  )
    (match recent-cycle
      found-cycle (ok found-cycle)
      (err err-not-found)
    )
  )
)

(define-read-only (calculate-portfolio-score (portfolio-id uint))
  (let (
    (current-block stacks-block-height)
    (risk-info (map-get? risk-analysis { portfolio-id: portfolio-id, analysis-block: current-block }))
  )
    (match risk-info
      data (let (
        (performance-weight u40)
        (risk-weight u30)
        (stability-weight u30)
        (performance-component (safe-division (* (get sharpe-measure data) performance-weight) u100))
        (risk-component (safe-division (* (- u10000 (get max-decline data)) risk-weight) u100))
        (stability-component (safe-division (* (- u10000 (get volatility-rating data)) stability-weight) u100))
        (total-score (+ performance-component (+ risk-component stability-component)))
      )
        (ok (min-value total-score u10000))
      )
      (ok u5000)
    )
  )
)

(define-read-only (get-rebalance-recommendation (portfolio-id uint))
  (let (
    (current-block stacks-block-height)
    (current-season (var-get active-season))
    (seasonal-multiplier (get-season-multiplier current-season))
  )
    (ok {
      recommended-block: (+ current-block (* seasonal-multiplier u50)),
      confidence-level: u75,
      risk-level: u500,
      expected-benefit: u300
    })
  )
)

;; Private Helper Functions

(define-private (get-season-multiplier (season-name (string-ascii 10)))
  (if (is-eq season-name "winter")
    u150
    (if (is-eq season-name "summer")
      u120
      (if (is-eq season-name "spring")
        u100
        u110
      )
    )
  )
)

(define-private (get-season-duration (season-name (string-ascii 10)))
  (if (is-eq season-name "winter")
    winter-period-blocks
    (if (is-eq season-name "summer")
      summer-period-blocks
      (if (is-eq season-name "spring")
        spring-period-blocks
        autumn-period-blocks
      )
    )
  )
)

(define-private (calculate-trend (start-val uint) (end-val uint))
  (if (> end-val start-val)
    "bullish"
    (if (< end-val start-val)
      "bearish"
      "neutral"
    )
  )
)

(define-private (calculate-performance-score (start-val uint) (end-val uint) (volatility uint))
  (let (
    (return-ratio (if (> start-val u0) (calculate-percentage end-val start-val) u10000))
    (risk-adjusted (if (> volatility u0) (safe-division return-ratio volatility) return-ratio))
  )
    (min-value risk-adjusted u10000)
  )
)

;; Public Functions

(define-public (record-season-analytics
  (portfolio-id uint)
  (season-name (string-ascii 10))
  (season-year uint)
  (initial-value uint)
  (final-value uint)
  (highest-value uint)
  (lowest-value uint)
  (transaction-count uint)
  (success-rate uint)
  (volatility-measure uint)
  (vault-contract <vault-interface>)
)
  (let (
    (analytics-key { portfolio-id: portfolio-id, season-name: season-name, season-year: season-year })
    (portfolio-exists (contract-call? vault-contract get-portfolio portfolio-id))
  )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (var-get analytics-active) err-unauthorized)
    (asserts! (is-ok portfolio-exists) err-not-found)
    (asserts! (is-some (unwrap! portfolio-exists err-not-found)) err-not-found)
    (asserts! (> final-value u0) err-invalid-parameter)
    (asserts! (>= highest-value initial-value) err-invalid-parameter)
    (asserts! (<= lowest-value initial-value) err-invalid-parameter)
    (asserts! (<= success-rate u10000) err-invalid-parameter)
    (asserts! (is-none (map-get? season-data analytics-key)) err-already-exists)
    
    (let (
      (trend-direction (calculate-trend initial-value final-value))
      (performance-score (calculate-performance-score initial-value final-value volatility-measure))
      (risk-score (min-value volatility-measure u10000))
    )
      (map-set season-data
        analytics-key
        {
          period-start: (- stacks-block-height (get-season-duration season-name)),
          period-end: stacks-block-height,
          initial-value: initial-value,
          final-value: final-value,
          highest-value: highest-value,
          lowest-value: lowest-value,
          transaction-count: transaction-count,
          success-rate: success-rate,
          volatility-measure: volatility-measure,
          performance-score: performance-score,
          risk-score: risk-score,
          trend-classification: trend-direction
        }
      )
      
      (ok true)
    )
  )
)

(define-public (create-rebalance-operation
  (target-portfolio uint)
  (operation-type (string-ascii 20))
  (rebalance-value uint)
  (expected-gain uint)
  (vault-contract <vault-interface>)
)
  (let (
    (operation-id (var-get next-cycle-id))
    (portfolio-exists (contract-call? vault-contract get-portfolio target-portfolio))
  )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (not (var-get rebalance-locked)) err-rebalance-locked)
    (asserts! (is-ok portfolio-exists) err-not-found)
    (asserts! (is-some (unwrap! portfolio-exists err-not-found)) err-not-found)
    (asserts! (> rebalance-value u0) err-invalid-parameter)
    
    (map-set rebalance-operations
      { operation-id: operation-id }
      {
        target-portfolio: target-portfolio,
        operation-type: operation-type,
        trigger-block: stacks-block-height,
        execution-block: none,
        rebalance-value: rebalance-value,
        expected-gain: expected-gain,
        actual-result: none,
        operation-status: "pending",
        operator: none
      }
    )
    
    (var-set next-cycle-id (+ operation-id u1))
    (ok operation-id)
  )
)

(define-public (execute-rebalance-operation (operation-id uint))
  (let (
    (operation-info (unwrap! (map-get? rebalance-operations { operation-id: operation-id }) err-not-found))
  )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (is-eq (get operation-status operation-info) "pending") err-invalid-parameter)
    (asserts! (not (var-get rebalance-locked)) err-rebalance-locked)
    
    (map-set rebalance-operations
      { operation-id: operation-id }
      (merge operation-info {
        execution-block: (some stacks-block-height),
        operation-status: "executed",
        operator: (some tx-sender)
      })
    )
    
    (ok true)
  )
)

(define-public (create-performance-forecast
  (portfolio-id uint)
  (target-season (string-ascii 10))
  (forecast-blocks uint)
  (projected-roi uint)
  (confidence-rating uint)
  (risk-rating uint)
  (market-outlook uint)
  (forecast-method (string-ascii 25))
)
  (let (
    (forecast-id (var-get next-prediction-id))
    (forecast-key { portfolio-id: portfolio-id, forecast-id: forecast-id })
  )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (var-get analytics-active) err-unauthorized)
    (asserts! (<= confidence-rating u100) err-invalid-parameter)
    (asserts! (<= risk-rating u10000) err-invalid-parameter)
    (asserts! (<= market-outlook u10000) err-invalid-parameter)
    (asserts! (> forecast-blocks u0) err-invalid-parameter)
    
    (map-set performance-forecasts
      forecast-key
      {
        target-season: target-season,
        forecast-blocks: forecast-blocks,
        projected-roi: projected-roi,
        confidence-rating: confidence-rating,
        risk-rating: risk-rating,
        market-outlook: market-outlook,
        forecast-method: forecast-method,
        forecaster: tx-sender,
        created-block: stacks-block-height
      }
    )
    
    (var-set next-prediction-id (+ forecast-id u1))
    (ok forecast-id)
  )
)

(define-public (record-risk-analysis
  (portfolio-id uint)
  (var-calc uint)
  (cvar-calc uint)
  (beta-measure uint)
  (alpha-measure uint)
  (sharpe-measure uint)
  (sortino-measure uint)
  (max-decline uint)
  (decline-period uint)
  (volatility-rating uint)
)
  (let (
    (analysis-key { portfolio-id: portfolio-id, analysis-block: stacks-block-height })
  )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (var-get analytics-active) err-unauthorized)
    (asserts! (<= var-calc u10000) err-invalid-parameter)
    (asserts! (<= cvar-calc u10000) err-invalid-parameter)
    (asserts! (<= max-decline u10000) err-invalid-parameter)
    (asserts! (is-none (map-get? risk-analysis analysis-key)) err-already-exists)
    
    (map-set risk-analysis
      analysis-key
      {
        var-calculation: var-calc,
        cvar-calculation: cvar-calc,
        beta-measure: beta-measure,
        alpha-measure: alpha-measure,
        sharpe-measure: sharpe-measure,
        sortino-measure: sortino-measure,
        max-decline: max-decline,
        decline-period: decline-period,
        volatility-rating: volatility-rating
      }
    )
    
    (ok true)
  )
)

(define-public (start-market-cycle
  (market-phase (string-ascii 15))
  (sentiment-score uint)
  (phase-strength uint)
  (affected-count uint)
)
  (let (
    (cycle-key { cycle-start-block: stacks-block-height })
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (<= sentiment-score u10000) err-invalid-parameter)
    (asserts! (<= phase-strength u10000) err-invalid-parameter)
    (asserts! (is-none (map-get? cycle-tracking cycle-key)) err-already-exists)
    
    (map-set cycle-tracking
      cycle-key
      {
        cycle-end-block: none,
        market-phase: market-phase,
        sentiment-score: sentiment-score,
        phase-strength: phase-strength,
        affected-count: affected-count
      }
    )
    
    (ok true)
  )
)

(define-public (update-active-season (new-season (string-ascii 10)))
  (let (
    (current-block stacks-block-height)
    (last-update (var-get season-last-updated))
    (min-duration u2000)
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (>= (- current-block last-update) min-duration) err-insufficient-time-passed)
    (asserts! (or (is-eq new-season "spring") 
                  (or (is-eq new-season "summer") 
                      (or (is-eq new-season "autumn") 
                          (is-eq new-season "winter")))) err-invalid-parameter)
    
    (var-set active-season new-season)
    (var-set season-last-updated current-block)
    
    (ok new-season)
  )
)

;; Administrative Functions

(define-public (toggle-analytics (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set analytics-active enabled)
    (ok enabled)
  )
)

(define-public (set-contract-pause (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused paused)
    (ok paused)
  )
)

(define-public (set-rebalance-lock (locked bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set rebalance-locked locked)
    (ok locked)
  )
)