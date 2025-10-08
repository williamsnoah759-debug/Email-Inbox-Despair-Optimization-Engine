;; title: reply-all-catastrophe-amplifier
;; version: 1.0.0
;; summary: Calculates optimal moments to accidentally reply-all with embarrassing personal information
;; description: Orchestrates communication disasters through timing optimization and content analysis

;; Error codes
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-INVALID-EMBARRASSMENT-LEVEL (err u201))
(define-constant ERR-MESSAGE-NOT-FOUND (err u202))
(define-constant ERR-AUDIENCE-TOO-SMALL (err u203))
(define-constant ERR-RECOVERY-IMPOSSIBLE (err u204))
(define-constant ERR-TIMING-CONFLICT (err u205))
(define-constant ERR-CONTENT-TOO-SAFE (err u206))

;; Catastrophe constants
(define-constant MAX-EMBARRASSMENT-FACTOR u100)
(define-constant MIN-AUDIENCE-SIZE u5)
(define-constant OPTIMAL-CRINGE-THRESHOLD u75)
(define-constant SOCIAL-DAMAGE-MULTIPLIER u42) ;; The answer to awkward everything
(define-constant RECOVERY-DIFFICULTY-BASE u88)
(define-constant TIMING-PRECISION-FACTOR u13)
(define-constant WEEKEND-AMPLIFIER u150) ;; Weekends make everything worse
(define-constant WORKDAY-MODIFIER u120)

;; Contract owner for emergency interventions
(define-constant CONTRACT-OWNER tx-sender)

;; System state variables
(define-data-var total-catastrophes uint u0)
(define-data-var system-enabled bool true)
(define-data-var global-cringe-multiplier uint u100)
(define-data-var emergency-brake-active bool false)
(define-data-var peak-embarrassment-hour uint u14) ;; 2 PM - optimal awkwardness time

;; Message analysis data structure
(define-map message-profiles
  { message-id: uint, sender: principal }
  {
    content-cringe-factor: uint,
    audience-size: uint,
    embarrassment-potential: uint,
    timing-score: uint,
    recovery-difficulty: uint,
    social-damage-estimate: uint,
    catastrophe-readiness: bool,
    last-analysis: uint
  }
)

;; Audience impact assessment
(define-map audience-analysis
  { message-id: uint, recipient-group: uint }
  {
    group-size: uint,
    social-hierarchy-impact: uint,
    professional-damage-risk: uint,
    personal-relationship-threat: uint,
    gossip-propagation-factor: uint,
    awkwardness-amplification: uint
  }
)

;; Catastrophe execution log
(define-map catastrophe-log
  { sender: principal, timestamp: uint }
  {
    message-id: uint,
    embarrassment-level: uint,
    audience-impact: uint,
    recovery-attempts: uint,
    social-damage-dealt: uint,
    lessons-learned: uint,
    regret-intensity: uint
  }
)

;; Timing optimization tracking
(define-map optimal-timing
  { sender: principal, time-slot: uint }
  {
    embarrassment-multiplier: uint,
    audience-availability: uint,
    distraction-level: uint,
    social-media-activity: uint,
    screenshot-probability: uint
  }
)

;; Recovery difficulty matrix
(define-map recovery-scenarios
  { scenario-id: uint }
  {
    base-difficulty: uint,
    time-to-damage-control: uint,
    explanation-complexity: uint,
    relationship-repair-cost: uint,
    professional-consequences: uint,
    long-term-embarrassment: uint
  }
)

;; Private helper function needed early
;; Calculate base recovery difficulty from embarrassment level
(define-private (calculate-base-recovery-difficulty (embarrassment-level uint))
  (+ RECOVERY-DIFFICULTY-BASE (/ (* embarrassment-level u30) u100))
)

;; Analyze message content for embarrassment potential
(define-public (analyze-embarrassment-potential 
  (message-id uint) 
  (content-sensitivity uint) 
  (personal-details-level uint) 
  (context-inappropriateness uint))
  (let (
    (sender tx-sender)
    (base-cringe (* content-sensitivity personal-details-level))
    (context-multiplier (+ u100 (* context-inappropriateness u25)))
    (embarrassment-score (/ (* base-cringe context-multiplier) u100))
    (final-cringe-factor (if (> embarrassment-score MAX-EMBARRASSMENT-FACTOR)
                         MAX-EMBARRASSMENT-FACTOR
                         embarrassment-score))
  )
    (asserts! (var-get system-enabled) ERR-UNAUTHORIZED)
    (asserts! (> content-sensitivity u0) ERR-CONTENT-TOO-SAFE)
    (asserts! (<= final-cringe-factor MAX-EMBARRASSMENT-FACTOR) ERR-INVALID-EMBARRASSMENT-LEVEL)
    
    (map-set message-profiles
      { message-id: message-id, sender: sender }
      {
        content-cringe-factor: final-cringe-factor,
        audience-size: u0, ;; To be set later
        embarrassment-potential: final-cringe-factor,
        timing-score: u0,
        recovery-difficulty: (calculate-base-recovery-difficulty final-cringe-factor),
        social-damage-estimate: u0,
        catastrophe-readiness: (>= final-cringe-factor OPTIMAL-CRINGE-THRESHOLD),
        last-analysis: stacks-block-height
      }
    )
    
    (ok final-cringe-factor)
  )
)

;; Calculate audience impact and social damage potential
(define-public (calculate-audience-impact 
  (message-id uint) 
  (recipient-count uint) 
  (professional-contacts uint) 
  (personal-friends uint) 
  (authority-figures uint))
  (let (
    (sender tx-sender)
    (message-data (unwrap! (map-get? message-profiles { message-id: message-id, sender: sender }) ERR-MESSAGE-NOT-FOUND))
    (total-recipients (+ professional-contacts personal-friends authority-figures))
  )
    (asserts! (>= total-recipients MIN-AUDIENCE-SIZE) ERR-AUDIENCE-TOO-SMALL)
    (asserts! (is-eq recipient-count total-recipients) ERR-INVALID-EMBARRASSMENT-LEVEL)
    
    (let (
      (hierarchy-damage (* authority-figures u200)) ;; Authority figures cause 2x damage
      (professional-risk (* professional-contacts u150))
      (personal-awkwardness (* personal-friends u100))
      (audience-multiplier (+ hierarchy-damage professional-risk personal-awkwardness))
      (social-damage (* (get content-cringe-factor message-data) (/ audience-multiplier u100)))
      (propagation-factor (calculate-gossip-spread total-recipients))
      (final-impact (* social-damage propagation-factor))
    )
      ;; Update audience analysis
      (map-set audience-analysis
        { message-id: message-id, recipient-group: u1 }
        {
          group-size: total-recipients,
          social-hierarchy-impact: hierarchy-damage,
          professional-damage-risk: professional-risk,
          personal-relationship-threat: personal-awkwardness,
          gossip-propagation-factor: propagation-factor,
          awkwardness-amplification: audience-multiplier
        }
      )
      
      ;; Update message profile with audience data
      (map-set message-profiles
        { message-id: message-id, sender: sender }
        (merge message-data {
          audience-size: total-recipients,
          social-damage-estimate: final-impact,
          recovery-difficulty: (+ (get recovery-difficulty message-data) 
                               (/ final-impact u10))
        })
      )
      
      (ok final-impact)
    )
  )
)

;; Execute perfectly timed catastrophic send
(define-public (trigger-catastrophic-send 
  (message-id uint) 
  (current-hour uint) 
  (day-of-week uint) 
  (social-context uint))
  (let (
    (sender tx-sender)
    (message-data (unwrap! (map-get? message-profiles { message-id: message-id, sender: sender }) ERR-MESSAGE-NOT-FOUND))
    (audience-data (unwrap! (map-get? audience-analysis { message-id: message-id, recipient-group: u1 }) ERR-AUDIENCE-TOO-SMALL))
  )
    (asserts! (var-get system-enabled) ERR-UNAUTHORIZED)
    (asserts! (not (var-get emergency-brake-active)) ERR-RECOVERY-IMPOSSIBLE)
    (asserts! (get catastrophe-readiness message-data) ERR-CONTENT-TOO-SAFE)
    
    (let (
      (timing-multiplier (calculate-timing-catastrophe-factor current-hour day-of-week))
      (context-amplifier (+ u100 (* social-context u30)))
      (base-embarrassment (get embarrassment-potential message-data))
      (audience-impact (get awkwardness-amplification audience-data))
      (catastrophic-score (* (* base-embarrassment timing-multiplier) (/ context-amplifier u100)))
      (final-damage (* catastrophic-score (/ audience-impact u100)))
      (recovery-complexity (calculate-post-catastrophe-recovery message-id final-damage))
    )
      ;; Log the catastrophe
      (map-set catastrophe-log
        { sender: sender, timestamp: stacks-block-height }
        {
          message-id: message-id,
          embarrassment-level: catastrophic-score,
          audience-impact: final-damage,
          recovery-attempts: u0,
          social-damage-dealt: final-damage,
          lessons-learned: u0, ;; Will be updated post-recovery
          regret-intensity: (if (<= catastrophic-score u100) catastrophic-score u100)
        }
      )
      
      ;; Update system statistics
      (var-set total-catastrophes (+ (var-get total-catastrophes) u1))
      
      ;; Check if emergency brake should be activated
      (if (> final-damage u9000) ;; Over 9000 damage units = emergency brake
        (var-set emergency-brake-active true)
        true
      )
      
      (ok {
        catastrophe-id: message-id,
        damage-dealt: final-damage,
        recovery-difficulty: recovery-complexity,
        regret-level: (if (<= catastrophic-score u100) catastrophic-score u100)
      })
    )
  )
)

;; Assess recovery difficulty and provide damage control recommendations
(define-public (measure-recovery-difficulty 
  (message-id uint) 
  (time-since-send uint) 
  (damage-control-attempts uint))
  (let (
    (sender tx-sender)
    (catastrophe-data (unwrap! (map-get? catastrophe-log { sender: sender, timestamp: (- stacks-block-height time-since-send) }) ERR-MESSAGE-NOT-FOUND))
    (initial-damage (get social-damage-dealt catastrophe-data))
  )
    (let (
      (time-penalty (* time-since-send u10)) ;; Damage compounds over time
      (attempt-fatigue (* damage-control-attempts u15)) ;; Each attempt makes it worse
      (social-media-spread (calculate-viral-coefficient initial-damage time-since-send))
      (relationship-deterioration (/ (* initial-damage time-since-send) u100))
      (total-recovery-difficulty (+ RECOVERY-DIFFICULTY-BASE 
                                  time-penalty 
                                  attempt-fatigue 
                                  social-media-spread 
                                  relationship-deterioration))
      (recovery-success-rate (if (> total-recovery-difficulty u100) 
                           u0 
                           (- u100 total-recovery-difficulty)))
    )
      ;; Update recovery scenario
      (map-set recovery-scenarios
        { scenario-id: message-id }
        {
          base-difficulty: total-recovery-difficulty,
          time-to-damage-control: time-since-send,
          explanation-complexity: attempt-fatigue,
          relationship-repair-cost: relationship-deterioration,
          professional-consequences: (/ initial-damage u10),
          long-term-embarrassment: social-media-spread
        }
      )
      
      ;; Update catastrophe log with recovery attempts
      (map-set catastrophe-log
        { sender: sender, timestamp: (- stacks-block-height time-since-send) }
        (merge catastrophe-data { recovery-attempts: damage-control-attempts })
      )
      
      (ok {
        recovery-difficulty: total-recovery-difficulty,
        success-probability: recovery-success-rate,
        recommended-strategy: (determine-recovery-strategy total-recovery-difficulty),
        long-term-damage: social-media-spread
      })
    )
  )
)

;; Optimize timing for maximum catastrophic impact
(define-public (optimize-catastrophe-timing 
  (preferred-hour uint) 
  (target-day uint) 
  (social-event-factor uint))
  (let (
    (sender tx-sender)
    (hour-multiplier (calculate-hourly-embarrassment-factor preferred-hour))
    (day-amplifier (calculate-daily-catastrophe-potential target-day))
    (event-context (+ u100 (* social-event-factor u25)))
    (optimal-score (* (* hour-multiplier day-amplifier) (/ event-context u100)))
  )
    (asserts! (and (>= preferred-hour u0) (<= preferred-hour u23)) ERR-TIMING-CONFLICT)
    (asserts! (and (>= target-day u1) (<= target-day u7)) ERR-TIMING-CONFLICT)
    
    (map-set optimal-timing
      { sender: sender, time-slot: (+ (* target-day u100) preferred-hour) }
      {
        embarrassment-multiplier: optimal-score,
        audience-availability: (calculate-audience-online-probability preferred-hour target-day),
        distraction-level: (calculate-distraction-factor preferred-hour),
        social-media-activity: (calculate-social-media-peak preferred-hour target-day),
        screenshot-probability: (calculate-screenshot-likelihood optimal-score)
      }
    )
    
    (ok optimal-score)
  )
)

;; Read-only functions for analysis and reporting

;; Get comprehensive embarrassment analysis
(define-read-only (get-embarrassment-analysis (message-id uint) (sender principal))
  (match (map-get? message-profiles { message-id: message-id, sender: sender })
    message-data (ok {
      cringe-factor: (get content-cringe-factor message-data),
      audience-size: (get audience-size message-data),
      embarrassment-potential: (get embarrassment-potential message-data),
      social-damage-estimate: (get social-damage-estimate message-data),
      catastrophe-ready: (get catastrophe-readiness message-data),
      recovery-difficulty: (get recovery-difficulty message-data)
    })
    ERR-MESSAGE-NOT-FOUND
  )
)

;; Get catastrophe statistics and system health
(define-read-only (get-catastrophe-stats)
  (ok {
    total-catastrophes: (var-get total-catastrophes),
    system-enabled: (var-get system-enabled),
    emergency-brake: (var-get emergency-brake-active),
    global-cringe-multiplier: (var-get global-cringe-multiplier),
    peak-embarrassment-hour: (var-get peak-embarrassment-hour)
  })
)

;; Get recovery scenario analysis
(define-read-only (get-recovery-analysis (scenario-id uint))
  (match (map-get? recovery-scenarios { scenario-id: scenario-id })
    scenario (ok {
      difficulty: (get base-difficulty scenario),
      time-factor: (get time-to-damage-control scenario),
      complexity: (get explanation-complexity scenario),
      relationship-cost: (get relationship-repair-cost scenario),
      professional-impact: (get professional-consequences scenario),
      lasting-embarrassment: (get long-term-embarrassment scenario)
    })
    ERR-MESSAGE-NOT-FOUND
  )
)

;; Private helper functions

;; Calculate gossip spread factor based on audience size
(define-private (calculate-gossip-spread (audience-size uint))
  (let (
    (base-spread (/ (* audience-size u150) u100))
    (viral-potential (if (> audience-size u20) u200 u100))
  )
    (/ (* base-spread viral-potential) u100)
  )
)

;; Calculate timing catastrophe factor
(define-private (calculate-timing-catastrophe-factor (hour uint) (day uint))
  (let (
    (hour-factor (calculate-hourly-embarrassment-factor hour))
    (day-factor (calculate-daily-catastrophe-potential day))
  )
    (/ (* hour-factor day-factor) u100)
  )
)

;; Calculate hourly embarrassment amplification
(define-private (calculate-hourly-embarrassment-factor (hour uint))
  (if (or (is-eq hour u14) (is-eq hour u15)) ;; 2-3 PM peak awkwardness
    u150
    (if (or (< hour u9) (> hour u17)) ;; Outside work hours
      u120
      u100
    )
  )
)

;; Calculate daily catastrophe potential
(define-private (calculate-daily-catastrophe-potential (day uint))
  (if (or (is-eq day u1) (is-eq day u7)) ;; Weekends amplify everything
    WEEKEND-AMPLIFIER
    WORKDAY-MODIFIER
  )
)

;; Calculate post-catastrophe recovery complexity
(define-private (calculate-post-catastrophe-recovery (message-id uint) (damage-level uint))
  (+ (* damage-level u2) (/ (* message-id u10) u100) RECOVERY-DIFFICULTY-BASE)
)

;; Calculate viral coefficient for social media spread
(define-private (calculate-viral-coefficient (initial-damage uint) (time-elapsed uint))
  (let (
    (base-viral (/ initial-damage u100))
    (time-multiplier (+ u100 (* time-elapsed u5)))
  )
    (/ (* base-viral time-multiplier) u100)
  )
)

;; Calculate audience online probability
(define-private (calculate-audience-online-probability (hour uint) (day uint))
  (let (
    (workday-online (if (and (>= hour u9) (<= hour u17)) u90 u60))
    (weekend-factor (if (or (is-eq day u1) (is-eq day u7)) u110 u100))
  )
    (/ (* workday-online weekend-factor) u100)
  )
)

;; Calculate distraction factor (lower = more focused attention on embarrassment)
(define-private (calculate-distraction-factor (hour uint))
  (if (or (is-eq hour u12) (is-eq hour u13)) ;; Lunch time = high attention
    u50
    (if (or (< hour u9) (> hour u18)) ;; Off hours = medium attention
      u75
      u60 ;; Work hours = focused attention on embarrassment
    )
  )
)

;; Calculate social media activity peak
(define-private (calculate-social-media-peak (hour uint) (day uint))
  (let (
    (peak-hours (or (is-eq hour u12) (is-eq hour u17) (is-eq hour u20)))
    (weekend-boost (if (or (is-eq day u1) (is-eq day u7)) u130 u100))
    (base-activity (if peak-hours u150 u100))
  )
    (/ (* base-activity weekend-boost) u100)
  )
)

;; Calculate screenshot likelihood
(define-private (calculate-screenshot-likelihood (catastrophe-score uint))
  (if (> catastrophe-score u80)
    u95 ;; Almost guaranteed screenshots
    (if (> catastrophe-score u50)
      u70 ;; High probability
      u30 ;; Moderate risk
    )
  )
)

;; Determine optimal recovery strategy
(define-private (determine-recovery-strategy (difficulty uint))
  (if (> difficulty u90)
    u4 ;; Nuclear option: delete everything and move countries
    (if (> difficulty u70)
      u3 ;; Damage control: elaborate excuses and apologies
      (if (> difficulty u40)
        u2 ;; Play it cool: pretend it was intentional
        u1 ;; Simple: brief acknowledgment and move on
      )
    )
  )
)

