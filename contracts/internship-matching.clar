;; title: internship-matching
;; version: 1.0.0
;; summary: InternX - Blockchain Internship Matching Platform
;; description: A decentralized platform connecting verified students with companies offering internship opportunities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-not-verified (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-invalid-params (err u106))
(define-constant err-internship-closed (err u107))
(define-constant err-application-exists (err u108))
(define-constant err-max-applicants-reached (err u109))
(define-constant err-invalid-transition (err u110))

;; Application status constants
(define-constant status-pending u1)
(define-constant status-accepted u2)
(define-constant status-rejected u3)
(define-constant status-completed u4)

;; Internship status constants
(define-constant internship-active u1)
(define-constant internship-closed u2)

;; Data Variables
(define-data-var next-internship-id uint u1)
(define-data-var next-application-id uint u1)
(define-data-var platform-fee uint u100) ;; in basis points (1% = 100)
(define-data-var total-students uint u0)
(define-data-var total-companies uint u0)
(define-data-var total-internships uint u0)
(define-data-var total-applications uint u0)

;; Student Profile Map
(define-map students
  principal
  {
    name: (string-ascii 100),
    email-hash: (string-ascii 64),
    institution: (string-ascii 100),
    verified: bool,
    reputation-score: uint,
    completed-internships: uint,
    registered-at: uint
  }
)

;; Student Skills Map (principal -> list of skills)
(define-map student-skills
  principal
  (list 20 (string-ascii 50))
)

;; Company Profile Map
(define-map companies
  principal
  {
    name: (string-ascii 100),
    industry: (string-ascii 50),
    description: (string-ascii 500),
    verified: bool,
    total-posted: uint,
    registered-at: uint
  }
)

;; Internship Map
(define-map internships
  uint
  {
    company: principal,
    title: (string-ascii 100),
    description: (string-ascii 1000),
    required-skills: (string-ascii 500),
    duration: uint, ;; in days
    stipend: uint,
    status: uint,
    max-applicants: uint,
    current-applicants: uint,
    created-at: uint
  }
)

;; Application Map
(define-map applications
  uint
  {
    student: principal,
    internship-id: uint,
    cover-letter: (string-ascii 1000),
    status: uint,
    applied-at: uint,
    reviewed-at: uint
  }
)

;; Student Applications Index (student -> list of application IDs)
(define-map student-applications-index
  principal
  (list 50 uint)
)

;; Internship Applications Index (internship-id -> list of application IDs)
(define-map internship-applications-index
  uint
  (list 100 uint)
)

;; Application Lookup (student + internship-id -> application-id)
(define-map application-lookup
  { student: principal, internship-id: uint }
  uint
)

;; Completed Internships Record
(define-map completed-internships
  { student: principal, internship-id: uint }
  {
    completed-at: uint,
    verified-by-company: bool
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (add-to-student-applications (student principal) (app-id uint))
  (let
    (
      (current-apps (default-to (list) (map-get? student-applications-index student)))
    )
    (map-set student-applications-index student (unwrap-panic (as-max-len? (append current-apps app-id) u50)))
    (ok true)
  )
)

(define-private (add-to-internship-applications (internship-id uint) (app-id uint))
  (let
    (
      (current-apps (default-to (list) (map-get? internship-applications-index internship-id)))
    )
    (map-set internship-applications-index internship-id (unwrap-panic (as-max-len? (append current-apps app-id) u100)))
    (ok true)
  )
)

;; Public Functions - Administrative

(define-public (verify-student (student principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? students student)
      student-data
        (begin
          (map-set students student (merge student-data { verified: true }))
          (ok true)
        )
      err-not-found
    )
  )
)

(define-public (verify-company (company principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? companies company)
      company-data
        (begin
          (map-set companies company (merge company-data { verified: true }))
          (ok true)
        )
      err-not-found
    )
  )
)

(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-params) ;; max 10%
    (var-set platform-fee new-fee)
    (ok true)
  )
)

;; Public Functions - Student

(define-public (register-student (name (string-ascii 100)) (email-hash (string-ascii 64)) (institution (string-ascii 100)))
  (let
    (
      (student tx-sender)
    )
    (asserts! (is-none (map-get? students student)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-params)
    (asserts! (> (len institution) u0) err-invalid-params)
    (map-set students student
      {
        name: name,
        email-hash: email-hash,
        institution: institution,
        verified: false,
        reputation-score: u0,
        completed-internships: u0,
        registered-at: stacks-block-height
      }
    )
    (var-set total-students (+ (var-get total-students) u1))
    (ok true)
  )
)

(define-public (update-student-profile (name (string-ascii 100)) (email-hash (string-ascii 64)) (institution (string-ascii 100)))
  (let
    (
      (student tx-sender)
    )
    (match (map-get? students student)
      student-data
        (begin
          (asserts! (> (len name) u0) err-invalid-params)
          (asserts! (> (len institution) u0) err-invalid-params)
          (map-set students student
            (merge student-data
              {
                name: name,
                email-hash: email-hash,
                institution: institution
              }
            )
          )
          (ok true)
        )
      err-not-found
    )
  )
)

(define-public (add-skill (skill (string-ascii 50)))
  (let
    (
      (student tx-sender)
      (current-skills (default-to (list) (map-get? student-skills student)))
    )
    (asserts! (is-some (map-get? students student)) err-not-found)
    (asserts! (> (len skill) u0) err-invalid-params)
    (map-set student-skills student (unwrap! (as-max-len? (append current-skills skill) u20) err-invalid-params))
    (ok true)
  )
)

(define-public (apply-for-internship (internship-id uint) (cover-letter (string-ascii 1000)))
  (let
    (
      (student tx-sender)
      (app-id (var-get next-application-id))
      (student-data (unwrap! (map-get? students student) err-not-found))
      (internship-data (unwrap! (map-get? internships internship-id) err-not-found))
    )
    (asserts! (get verified student-data) err-not-verified)
    (asserts! (is-eq (get status internship-data) internship-active) err-internship-closed)
    (asserts! (< (get current-applicants internship-data) (get max-applicants internship-data)) err-max-applicants-reached)
    (asserts! (is-none (map-get? application-lookup { student: student, internship-id: internship-id })) err-application-exists)
    (asserts! (> (len cover-letter) u0) err-invalid-params)
    
    ;; Create application
    (map-set applications app-id
      {
        student: student,
        internship-id: internship-id,
        cover-letter: cover-letter,
        status: status-pending,
        applied-at: stacks-block-height,
        reviewed-at: u0
      }
    )
    
    ;; Update lookup
    (map-set application-lookup { student: student, internship-id: internship-id } app-id)
    
    ;; Update indexes
    (unwrap! (add-to-student-applications student app-id) err-invalid-params)
    (unwrap! (add-to-internship-applications internship-id app-id) err-invalid-params)
    
    ;; Update internship applicant count
    (map-set internships internship-id
      (merge internship-data { current-applicants: (+ (get current-applicants internship-data) u1) })
    )
    
    ;; Increment counters
    (var-set next-application-id (+ app-id u1))
    (var-set total-applications (+ (var-get total-applications) u1))
    
    (ok app-id)
  )
)

(define-public (complete-internship (internship-id uint))
  (let
    (
      (student tx-sender)
      (app-id (unwrap! (map-get? application-lookup { student: student, internship-id: internship-id }) err-not-found))
      (app-data (unwrap! (map-get? applications app-id) err-not-found))
    )
    (asserts! (is-eq (get status app-data) status-accepted) err-invalid-transition)
    
    ;; Mark application as completed
    (map-set applications app-id (merge app-data { status: status-completed }))
    
    ;; Record completion
    (map-set completed-internships { student: student, internship-id: internship-id }
      {
        completed-at: stacks-block-height,
        verified-by-company: false
      }
    )
    
    (ok true)
  )
)

;; Public Functions - Company

(define-public (register-company (name (string-ascii 100)) (industry (string-ascii 50)) (description (string-ascii 500)))
  (let
    (
      (company tx-sender)
    )
    (asserts! (is-none (map-get? companies company)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-params)
    (asserts! (> (len industry) u0) err-invalid-params)
    (map-set companies company
      {
        name: name,
        industry: industry,
        description: description,
        verified: false,
        total-posted: u0,
        registered-at: stacks-block-height
      }
    )
    (var-set total-companies (+ (var-get total-companies) u1))
    (ok true)
  )
)

(define-public (update-company-profile (name (string-ascii 100)) (industry (string-ascii 50)) (description (string-ascii 500)))
  (let
    (
      (company tx-sender)
    )
    (match (map-get? companies company)
      company-data
        (begin
          (asserts! (> (len name) u0) err-invalid-params)
          (asserts! (> (len industry) u0) err-invalid-params)
          (map-set companies company
            (merge company-data
              {
                name: name,
                industry: industry,
                description: description
              }
            )
          )
          (ok true)
        )
      err-not-found
    )
  )
)

(define-public (create-internship 
  (title (string-ascii 100))
  (description (string-ascii 1000))
  (required-skills (string-ascii 500))
  (duration uint)
  (stipend uint)
  (max-applicants uint)
)
  (let
    (
      (company tx-sender)
      (internship-id (var-get next-internship-id))
      (company-data (unwrap! (map-get? companies company) err-not-found))
    )
    (asserts! (get verified company-data) err-not-verified)
    (asserts! (> (len title) u0) err-invalid-params)
    (asserts! (> (len description) u0) err-invalid-params)
    (asserts! (> duration u0) err-invalid-params)
    (asserts! (> max-applicants u0) err-invalid-params)
    
    (map-set internships internship-id
      {
        company: company,
        title: title,
        description: description,
        required-skills: required-skills,
        duration: duration,
        stipend: stipend,
        status: internship-active,
        max-applicants: max-applicants,
        current-applicants: u0,
        created-at: stacks-block-height
      }
    )
    
    ;; Update company stats
    (map-set companies company
      (merge company-data { total-posted: (+ (get total-posted company-data) u1) })
    )
    
    ;; Increment counters
    (var-set next-internship-id (+ internship-id u1))
    (var-set total-internships (+ (var-get total-internships) u1))
    
    (ok internship-id)
  )
)

(define-public (update-internship
  (internship-id uint)
  (title (string-ascii 100))
  (description (string-ascii 1000))
  (required-skills (string-ascii 500))
  (duration uint)
  (stipend uint)
)
  (let
    (
      (company tx-sender)
      (internship-data (unwrap! (map-get? internships internship-id) err-not-found))
    )
    (asserts! (is-eq (get company internship-data) company) err-unauthorized)
    (asserts! (> (len title) u0) err-invalid-params)
    (asserts! (> (len description) u0) err-invalid-params)
    (asserts! (> duration u0) err-invalid-params)
    
    (map-set internships internship-id
      (merge internship-data
        {
          title: title,
          description: description,
          required-skills: required-skills,
          duration: duration,
          stipend: stipend
        }
      )
    )
    (ok true)
  )
)

(define-public (close-internship (internship-id uint))
  (let
    (
      (company tx-sender)
      (internship-data (unwrap! (map-get? internships internship-id) err-not-found))
    )
    (asserts! (is-eq (get company internship-data) company) err-unauthorized)
    (asserts! (is-eq (get status internship-data) internship-active) err-invalid-status)
    
    (map-set internships internship-id
      (merge internship-data { status: internship-closed })
    )
    (ok true)
  )
)

(define-public (review-application (application-id uint) (accept bool))
  (let
    (
      (company tx-sender)
      (app-data (unwrap! (map-get? applications application-id) err-not-found))
      (internship-data (unwrap! (map-get? internships (get internship-id app-data)) err-not-found))
      (new-status (if accept status-accepted status-rejected))
    )
    (asserts! (is-eq (get company internship-data) company) err-unauthorized)
    (asserts! (is-eq (get status app-data) status-pending) err-invalid-transition)
    
    (map-set applications application-id
      (merge app-data
        {
          status: new-status,
          reviewed-at: stacks-block-height
        }
      )
    )
    (ok true)
  )
)

(define-public (verify-completion (student principal) (internship-id uint))
  (let
    (
      (company tx-sender)
      (internship-data (unwrap! (map-get? internships internship-id) err-not-found))
      (completion-data (unwrap! (map-get? completed-internships { student: student, internship-id: internship-id }) err-not-found))
      (student-data (unwrap! (map-get? students student) err-not-found))
    )
    (asserts! (is-eq (get company internship-data) company) err-unauthorized)
    
    ;; Update completion record
    (map-set completed-internships { student: student, internship-id: internship-id }
      (merge completion-data { verified-by-company: true })
    )
    
    ;; Update student stats
    (map-set students student
      (merge student-data
        {
          completed-internships: (+ (get completed-internships student-data) u1),
          reputation-score: (+ (get reputation-score student-data) u10)
        }
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-student-profile (student principal))
  (ok (map-get? students student))
)

(define-read-only (get-student-skills (student principal))
  (ok (map-get? student-skills student))
)

(define-read-only (get-company-profile (company principal))
  (ok (map-get? companies company))
)

(define-read-only (get-internship-details (internship-id uint))
  (ok (map-get? internships internship-id))
)

(define-read-only (get-application-details (application-id uint))
  (ok (map-get? applications application-id))
)

(define-read-only (get-application-status (student principal) (internship-id uint))
  (match (map-get? application-lookup { student: student, internship-id: internship-id })
    app-id (ok (map-get? applications app-id))
    (ok none)
  )
)

(define-read-only (get-student-applications (student principal))
  (ok (map-get? student-applications-index student))
)

(define-read-only (get-internship-applications (internship-id uint))
  (ok (map-get? internship-applications-index internship-id))
)

(define-read-only (get-completion-record (student principal) (internship-id uint))
  (ok (map-get? completed-internships { student: student, internship-id: internship-id }))
)

(define-read-only (is-student-verified (student principal))
  (match (map-get? students student)
    student-data (ok (get verified student-data))
    (ok false)
  )
)

(define-read-only (is-company-verified (company principal))
  (match (map-get? companies company)
    company-data (ok (get verified company-data))
    (ok false)
  )
)

(define-read-only (get-platform-stats)
  (ok {
    total-students: (var-get total-students),
    total-companies: (var-get total-companies),
    total-internships: (var-get total-internships),
    total-applications: (var-get total-applications),
    platform-fee: (var-get platform-fee)
  })
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

