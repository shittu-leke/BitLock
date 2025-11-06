;; Title: BitLock Protocol
;;
;; Summary:
;; Transform idle Bitcoin into productive capital through trustless collateralization.
;; Access stablecoin liquidity while preserving Bitcoin holdings and price exposure.
;;
;; Description:
;; BitLock brings institutional-grade collateralized lending to Bitcoin via Stacks.
;; Lock BTC, mint stablecoins against your position, and keep full control of your
;; assets. Algorithmic risk management ensures protocol safety through automated
;; health monitoring and smart liquidation triggers.

;; CONSTANTS & ERROR DEFINITIONS

;; Core protocol constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant VALID-ASSETS (list "BTC" "STX"))

;; Error codes - Authorization & Validation
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u101))
(define-constant ERR-BELOW-MINIMUM (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-ALREADY-INITIALIZED (err u104))
(define-constant ERR-NOT-INITIALIZED (err u105))
(define-constant ERR-INVALID-LIQUIDATION (err u106))

;; Error codes - Loan Operations
(define-constant ERR-LOAN-NOT-FOUND (err u107))
(define-constant ERR-LOAN-NOT-ACTIVE (err u108))
(define-constant ERR-INVALID-LOAN-ID (err u109))

;; Error codes - Oracle & Pricing
(define-constant ERR-INVALID-PRICE (err u110))
(define-constant ERR-INVALID-ASSET (err u111))

;; DATA VARIABLES

;; Platform configuration
(define-data-var platform-initialized bool false)
(define-data-var minimum-collateral-ratio uint u150)
(define-data-var liquidation-threshold uint u120)
(define-data-var platform-fee-rate uint u1)

;; Protocol metrics
(define-data-var total-btc-locked uint u0)
(define-data-var total-loans-issued uint u0)

;; DATA MAPS

;; Loan position tracking
(define-map loans
  { loan-id: uint }
  {
    borrower: principal,
    collateral-amount: uint,
    loan-amount: uint,
    interest-rate: uint,
    start-height: uint,
    last-interest-calc: uint,
    status: (string-ascii 20)
  }
)

;; User loan index
(define-map user-loans
  { user: principal }
  { active-loans: (list 10 uint) }
)

;; Price oracle feeds
(define-map collateral-prices
  { asset: (string-ascii 3) }
  { price: uint }
)

;; READ-ONLY FUNCTIONS

(define-read-only (get-loan-details (loan-id uint))
  (map-get? loans {loan-id: loan-id})
)