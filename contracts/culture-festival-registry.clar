;; Cultural Festival Registry - CultureNet
;; A comprehensive smart contract for preserving cultural traditions through festival registration
;; and community-driven cultural documentation on the blockchain

;; ===========================================
;; CONSTANTS
;; ===========================================

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-INSUFFICIENT-FUNDS (err u402))
(define-constant ERR-FESTIVAL-ENDED (err u410))
(define-constant ERR-INVALID-DATE (err u411))
(define-constant ERR-NOT-COMMUNITY-MEMBER (err u412))

;; Registration fees
(define-constant FESTIVAL-REGISTRATION-FEE u1000000) ;; 1 STX
(define-constant COMMUNITY-REGISTRATION-FEE u500000) ;; 0.5 STX

;; Maximum values
(define-constant MAX-STRING-LENGTH u256)
(define-constant MAX-EVENTS-PER-FESTIVAL u50)

;; ===========================================
;; DATA VARIABLES
;; ===========================================

;; Festival counter for unique IDs
(define-data-var festival-id-nonce uint u0)

;; Cultural artifact counter
(define-data-var artifact-id-nonce uint u0)

;; Community counter
(define-data-var community-id-nonce uint u0)

;; Event counter
(define-data-var event-id-nonce uint u0)

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Platform treasury
(define-data-var treasury-balance uint u0)

;; ===========================================
;; DATA MAPS
;; ===========================================

;; Festival registry - stores all festival information
(define-map festivals
  uint ;; festival-id
  {
    name: (string-ascii 256),
    description: (string-ascii 512),
    location: (string-ascii 256),
    region: (string-ascii 128),
    start-date: uint,
    end-date: uint,
    organizer: principal,
    community-id: uint,
    cultural-significance: (string-ascii 512),
    status: (string-ascii 32), ;; "active", "completed", "cancelled"
    created-at: uint,
    participant-count: uint,
    is-verified: bool
  }
)

;; Cultural artifacts and traditions
(define-map cultural-artifacts
  uint ;; artifact-id
  {
    name: (string-ascii 256),
    description: (string-ascii 512),
    cultural-context: (string-ascii 512),
    associated-festival-id: uint,
    historical-significance: (string-ascii 512),
    region: (string-ascii 128),
    created-by: principal,
    created-at: uint,
    verification-status: (string-ascii 32), ;; "pending", "verified", "disputed"
    documentation-uri: (string-ascii 256)
  }
)

;; Cultural communities
(define-map communities
  uint ;; community-id
  {
    name: (string-ascii 256),
    description: (string-ascii 512),
    region: (string-ascii 128),
    cultural-traditions: (string-ascii 512),
    founder: principal,
    created-at: uint,
    member-count: uint,
    verified-status: bool,
    contact-info: (string-ascii 256)
  }
)

;; Community membership
(define-map community-members
  {community-id: uint, member: principal}
  {
    joined-at: uint,
    role: (string-ascii 64), ;; "member", "ambassador", "elder"
    contributions: uint,
    is-active: bool
  }
)

;; Festival events
(define-map festival-events
  uint ;; event-id
  {
    festival-id: uint,
    name: (string-ascii 256),
    description: (string-ascii 512),
    event-date: uint,
    location: (string-ascii 256),
    organizer: principal,
    max-attendees: uint,
    current-attendees: uint,
    status: (string-ascii 32), ;; "scheduled", "ongoing", "completed", "cancelled"
    cultural-practice: (string-ascii 512)
  }
)

;; Event attendance tracking
(define-map event-attendance
  {event-id: uint, attendee: principal}
  {
    registered-at: uint,
    attended: bool,
    feedback-provided: bool,
    cultural-learning: (string-ascii 512)
  }
)

;; Festival ratings and reviews
(define-map festival-reviews
  {festival-id: uint, reviewer: principal}
  {
    rating: uint, ;; 1-5 stars
    review: (string-ascii 512),
    cultural-authenticity: uint, ;; 1-5 rating
    educational-value: uint, ;; 1-5 rating
    created-at: uint
  }
)

;; Cultural preservation contributions
(define-map cultural-contributions
  {contributor: principal, type: (string-ascii 64)}
  {
    total-contributions: uint,
    reputation-score: uint,
    badges-earned: (list 10 (string-ascii 64)),
    last-contribution: uint
  }
)

;; ===========================================
;; PUBLIC FUNCTIONS - FESTIVAL MANAGEMENT
;; ===========================================

;; Register a new cultural festival
(define-public (register-festival
    (name (string-ascii 256))
    (description (string-ascii 512))
    (location (string-ascii 256))
    (region (string-ascii 128))
    (start-date uint)
    (end-date uint)
    (community-id uint)
    (cultural-significance (string-ascii 512))
  )
  (let (
    (festival-id (+ (var-get festival-id-nonce) u1))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    ;; Validate inputs
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> start-date current-time) ERR-INVALID-DATE)
    (asserts! (> end-date start-date) ERR-INVALID-DATE)
    
    ;; Check if community exists
    (asserts! (is-some (map-get? communities community-id)) ERR-NOT-FOUND)
    
    ;; Transfer registration fee
    (try! (stx-transfer? FESTIVAL-REGISTRATION-FEE tx-sender (var-get contract-owner)))
    
    ;; Store festival data
    (map-set festivals festival-id {
      name: name,
      description: description,
      location: location,
      region: region,
      start-date: start-date,
      end-date: end-date,
      organizer: tx-sender,
      community-id: community-id,
      cultural-significance: cultural-significance,
      status: "active",
      created-at: current-time,
      participant-count: u0,
      is-verified: false
    })
    
    ;; Update festival counter
    (var-set festival-id-nonce festival-id)
    
    ;; Update treasury
    (var-set treasury-balance (+ (var-get treasury-balance) FESTIVAL-REGISTRATION-FEE))
    
    (ok festival-id)
  )
)

;; Update festival information (only by organizer)
(define-public (update-festival-info
    (festival-id uint)
    (description (string-ascii 512))
    (cultural-significance (string-ascii 512))
  )
  (let (
    (festival (unwrap! (map-get? festivals festival-id) ERR-NOT-FOUND))
  )
    ;; Check authorization
    (asserts! (is-eq tx-sender (get organizer festival)) ERR-NOT-AUTHORIZED)
    
    ;; Update festival
    (map-set festivals festival-id (merge festival {
      description: description,
      cultural-significance: cultural-significance
    }))
    
    (ok true)
  )
)

;; Verify a festival (only by contract owner or community ambassadors)
(define-public (verify-festival (festival-id uint))
  (let (
    (festival (unwrap! (map-get? festivals festival-id) ERR-NOT-FOUND))
    (community-membership (map-get? community-members {community-id: (get community-id festival), member: tx-sender}))
  )
    ;; Check if caller is owner or community ambassador
    (asserts! (or 
      (is-eq tx-sender (var-get contract-owner))
      (and (is-some community-membership) 
           (is-eq (get role (unwrap-panic community-membership)) "ambassador"))
    ) ERR-NOT-AUTHORIZED)
    
    ;; Verify festival
    (map-set festivals festival-id (merge festival {is-verified: true}))
    
    (ok true)
  )
)

;; ===========================================
;; PUBLIC FUNCTIONS - CULTURAL DOCUMENTATION
;; ===========================================

;; Add a cultural artifact or tradition
(define-public (add-cultural-artifact
    (name (string-ascii 256))
    (description (string-ascii 512))
    (cultural-context (string-ascii 512))
    (festival-id uint)
    (historical-significance (string-ascii 512))
    (region (string-ascii 128))
    (documentation-uri (string-ascii 256))
  )
  (let (
    (artifact-id (+ (var-get artifact-id-nonce) u1))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    ;; Validate inputs
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-some (map-get? festivals festival-id)) ERR-NOT-FOUND)
    
    ;; Store artifact
    (map-set cultural-artifacts artifact-id {
      name: name,
      description: description,
      cultural-context: cultural-context,
      associated-festival-id: festival-id,
      historical-significance: historical-significance,
      region: region,
      created-by: tx-sender,
      created-at: current-time,
      verification-status: "pending",
      documentation-uri: documentation-uri
    })
    
    ;; Update artifact counter
    (var-set artifact-id-nonce artifact-id)
    
    (ok artifact-id)
  )
)

;; Verify cultural artifact
(define-public (verify-cultural-artifact (artifact-id uint))
  (let (
    (artifact (unwrap! (map-get? cultural-artifacts artifact-id) ERR-NOT-FOUND))
    (festival (unwrap! (map-get? festivals (get associated-festival-id artifact)) ERR-NOT-FOUND))
    (community-membership (map-get? community-members {community-id: (get community-id festival), member: tx-sender}))
  )
    ;; Check authorization (owner or community elder/ambassador)
    (asserts! (or 
      (is-eq tx-sender (var-get contract-owner))
      (and (is-some community-membership)
           (or (is-eq (get role (unwrap-panic community-membership)) "ambassador")
               (is-eq (get role (unwrap-panic community-membership)) "elder")))
    ) ERR-NOT-AUTHORIZED)
    
    ;; Verify artifact
    (map-set cultural-artifacts artifact-id (merge artifact {verification-status: "verified"}))
    
    (ok true)
  )
)

;; ===========================================
;; PUBLIC FUNCTIONS - COMMUNITY MANAGEMENT
;; ===========================================

;; Register a new cultural community
(define-public (register-community
    (name (string-ascii 256))
    (description (string-ascii 512))
    (region (string-ascii 128))
    (cultural-traditions (string-ascii 512))
    (contact-info (string-ascii 256))
  )
  (let (
    (community-id (+ (var-get community-id-nonce) u1))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    ;; Validate inputs
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    
    ;; Transfer registration fee
    (try! (stx-transfer? COMMUNITY-REGISTRATION-FEE tx-sender (var-get contract-owner)))
    
    ;; Store community
    (map-set communities community-id {
      name: name,
      description: description,
      region: region,
      cultural-traditions: cultural-traditions,
      founder: tx-sender,
      created-at: current-time,
      member-count: u1,
      verified-status: false,
      contact-info: contact-info
    })
    
    ;; Add founder as first member with ambassador role
    (map-set community-members {community-id: community-id, member: tx-sender} {
      joined-at: current-time,
      role: "ambassador",
      contributions: u0,
      is-active: true
    })
    
    ;; Update community counter
    (var-set community-id-nonce community-id)
    
    ;; Update treasury
    (var-set treasury-balance (+ (var-get treasury-balance) COMMUNITY-REGISTRATION-FEE))
    
    (ok community-id)
  )
)

;; Join a cultural community
(define-public (join-community (community-id uint))
  (let (
    (community (unwrap! (map-get? communities community-id) ERR-NOT-FOUND))
    (existing-membership (map-get? community-members {community-id: community-id, member: tx-sender}))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    ;; Check if already a member
    (asserts! (is-none existing-membership) ERR-ALREADY-EXISTS)
    
    ;; Add as member
    (map-set community-members {community-id: community-id, member: tx-sender} {
      joined-at: current-time,
      role: "member",
      contributions: u0,
      is-active: true
    })
    
    ;; Update member count
    (map-set communities community-id (merge community {
      member-count: (+ (get member-count community) u1)
    }))
    
    (ok true)
  )
)

;; Assign cultural ambassador role
(define-public (assign-cultural-ambassador (community-id uint) (member principal))
  (let (
    (community (unwrap! (map-get? communities community-id) ERR-NOT-FOUND))
    (caller-membership (unwrap! (map-get? community-members {community-id: community-id, member: tx-sender}) ERR-NOT-AUTHORIZED))
    (member-record (unwrap! (map-get? community-members {community-id: community-id, member: member}) ERR-NOT-FOUND))
  )
    ;; Check if caller is founder or ambassador
    (asserts! (or 
      (is-eq tx-sender (get founder community))
      (is-eq (get role caller-membership) "ambassador")
    ) ERR-NOT-AUTHORIZED)
    
    ;; Update member role
    (map-set community-members {community-id: community-id, member: member} 
      (merge member-record {role: "ambassador"})
    )
    
    (ok true)
  )
)

;; ===========================================
;; PUBLIC FUNCTIONS - EVENT MANAGEMENT
;; ===========================================

;; Schedule a festival event
(define-public (schedule-festival-event
    (festival-id uint)
    (name (string-ascii 256))
    (description (string-ascii 512))
    (event-date uint)
    (location (string-ascii 256))
    (max-attendees uint)
    (cultural-practice (string-ascii 512))
  )
  (let (
    (festival (unwrap! (map-get? festivals festival-id) ERR-NOT-FOUND))
    (event-id (+ (var-get event-id-nonce) u1))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    ;; Check authorization
    (asserts! (is-eq tx-sender (get organizer festival)) ERR-NOT-AUTHORIZED)
    
    ;; Validate event date
    (asserts! (and (>= event-date (get start-date festival)) 
                   (<= event-date (get end-date festival))) ERR-INVALID-DATE)
    
    ;; Create event
    (map-set festival-events event-id {
      festival-id: festival-id,
      name: name,
      description: description,
      event-date: event-date,
      location: location,
      organizer: tx-sender,
      max-attendees: max-attendees,
      current-attendees: u0,
      status: "scheduled",
      cultural-practice: cultural-practice
    })
    
    ;; Update event counter
    (var-set event-id-nonce event-id)
    
    (ok event-id)
  )
)

;; Register for event attendance
(define-public (register-for-event (event-id uint))
  (let (
    (event (unwrap! (map-get? festival-events event-id) ERR-NOT-FOUND))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
    (existing-registration (map-get? event-attendance {event-id: event-id, attendee: tx-sender}))
  )
    ;; Check if already registered
    (asserts! (is-none existing-registration) ERR-ALREADY-EXISTS)
    
    ;; Check capacity
    (asserts! (< (get current-attendees event) (get max-attendees event)) ERR-INSUFFICIENT-FUNDS)
    
    ;; Register attendance
    (map-set event-attendance {event-id: event-id, attendee: tx-sender} {
      registered-at: current-time,
      attended: false,
      feedback-provided: false,
      cultural-learning: ""
    })
    
    ;; Update attendee count
    (map-set festival-events event-id (merge event {
      current-attendees: (+ (get current-attendees event) u1)
    }))
    
    (ok true)
  )
)

;; Submit festival review
(define-public (submit-festival-review
    (festival-id uint)
    (rating uint)
    (review (string-ascii 512))
    (cultural-authenticity uint)
    (educational-value uint)
  )
  (let (
    (festival (unwrap! (map-get? festivals festival-id) ERR-NOT-FOUND))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
    (existing-review (map-get? festival-reviews {festival-id: festival-id, reviewer: tx-sender}))
  )
    ;; Validate ratings (1-5)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-INPUT)
    (asserts! (and (>= cultural-authenticity u1) (<= cultural-authenticity u5)) ERR-INVALID-INPUT)
    (asserts! (and (>= educational-value u1) (<= educational-value u5)) ERR-INVALID-INPUT)
    
    ;; Check if already reviewed
    (asserts! (is-none existing-review) ERR-ALREADY-EXISTS)
    
    ;; Submit review
    (map-set festival-reviews {festival-id: festival-id, reviewer: tx-sender} {
      rating: rating,
      review: review,
      cultural-authenticity: cultural-authenticity,
      educational-value: educational-value,
      created-at: current-time
    })
    
    (ok true)
  )
)

;; ===========================================
;; READ-ONLY FUNCTIONS
;; ===========================================

;; Get festival details
(define-read-only (get-festival-details (festival-id uint))
  (map-get? festivals festival-id)
)

;; Get community information
(define-read-only (get-community-info (community-id uint))
  (map-get? communities community-id)
)

;; Get cultural artifact details
(define-read-only (get-cultural-artifact (artifact-id uint))
  (map-get? cultural-artifacts artifact-id)
)

;; Get event details
(define-read-only (get-event-details (event-id uint))
  (map-get? festival-events event-id)
)

;; Check community membership
(define-read-only (get-community-membership (community-id uint) (member principal))
  (map-get? community-members {community-id: community-id, member: member})
)

;; Get festival review
(define-read-only (get-festival-review (festival-id uint) (reviewer principal))
  (map-get? festival-reviews {festival-id: festival-id, reviewer: reviewer})
)

;; Get cultural contribution stats
(define-read-only (get-cultural-contributions (contributor principal) (contribution-type (string-ascii 64)))
  (map-get? cultural-contributions {contributor: contributor, type: contribution-type})
)

;; Get festival count
(define-read-only (get-festival-count)
  (var-get festival-id-nonce)
)

;; Get community count
(define-read-only (get-community-count)
  (var-get community-id-nonce)
)

;; Get artifact count
(define-read-only (get-artifact-count)
  (var-get artifact-id-nonce)
)

;; Get event count
(define-read-only (get-event-count)
  (var-get event-id-nonce)
)

;; Get treasury balance
(define-read-only (get-treasury-balance)
  (var-get treasury-balance)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; ===========================================
;; PRIVATE FUNCTIONS
;; ===========================================

;; Update cultural contribution tracking
(define-private (update-cultural-contribution (contributor principal) (contribution-type (string-ascii 64)) (points uint))
  (let (
    (existing-contribution (default-to 
      {total-contributions: u0, reputation-score: u0, badges-earned: (list), last-contribution: u0}
      (map-get? cultural-contributions {contributor: contributor, type: contribution-type})
    ))
    (current-time (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))))
  )
    (map-set cultural-contributions {contributor: contributor, type: contribution-type} {
      total-contributions: (+ (get total-contributions existing-contribution) u1),
      reputation-score: (+ (get reputation-score existing-contribution) points),
      badges-earned: (get badges-earned existing-contribution),
      last-contribution: current-time
    })
    (ok true)
  )
)

