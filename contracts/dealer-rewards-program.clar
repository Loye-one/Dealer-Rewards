;; ---------------------------------------------------------
;; Contract: dealer-rewards-program.clar
;; Description: A fungible token-based loyalty rewards program.
;; The dealership (contract owner) can mint reward points to
;; customers, who can then redeem them for services.
;;
;; Version: 1.1.0
;; ---------------------------------------------------------

;; --- Trait Definitions ---
;; Standard FT trait for compatibility.
(define-trait ft-trait
  ((transfer (uint principal principal) (response bool uint))
   (get-name () (response (string-ascii 32) uint))
   (get-symbol () (response (string-ascii 10) uint))
   (get-decimals () (response uint uint))
   (get-balance (principal) (response uint uint))
   (get-total-supply () (response uint uint))
   (get-token-uri () (response (optional (string-ascii 256)) uint))))

;; --- Fungible Token Definition ---
(define-fungible-token dealer-reward-token)

;; --- Constants and Errors ---
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-SAME-SENDER-RECIPIENT (err u104))

;; --- Data Storage ---
;; These variables define the metadata for our fungible token.
(define-data-var token-name (string-ascii 32) "Dealer Rewards Token")
(define-data-var token-symbol (string-ascii 10) "DLR-RWD")
(define-data-var token-uri (string-ascii 256) "https://dealership.com/rewards/metadata.json")
;; The number of decimal places for the token. u2 means 100 tokens = 1.00.
(define-data-var token-decimals uint u2)
;; Manual tracking of total supply since ft-get-total-supply is not available in Clarinet 0.31.1
(define-data-var total-supply uint u0)

;; =========================================================
;; --- Administrative / Dealer Functions ---
;; =========================================================

;; @desc Mints new reward tokens and awards them to a customer.
;;       Can only be called by the dealership (contract owner).
;; @param amount: The number of tokens to mint (in the smallest unit).
;; @param recipient: The customer's principal address.
;; @returns (response bool uint)
(define-public (award-points (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (ft-mint? dealer-reward-token amount recipient))
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok true)
  )
)

;; @desc Allows the dealership to update token metadata.
;; @param new-name: The new name for the token.
;; @param new-symbol: The new symbol for the token.
;; @param new-uri: The new metadata URI.
;; @returns (response bool uint)
(define-public (update-token-metadata 
  (new-name (string-ascii 32)) 
  (new-symbol (string-ascii 10)) 
  (new-uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set token-name new-name)
    (var-set token-symbol new-symbol)
    (var-set token-uri new-uri)
    (ok true)
  )
)

;; =========================================================
;; --- Customer Functions ---
;; =========================================================

;; @desc A customer redeems their reward points. This 'burns' the tokens
;;       from their balance and sends them to the dealership owner,
;;       effectively taking them out of active circulation for the user.
;; @param amount: The number of points to redeem.
;; @returns (response bool uint)
(define-public (redeem-points (amount uint))
  (let ((current-balance (ft-get-balance dealer-reward-token tx-sender)))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)
    ;; Transfer the points from the customer to the dealership owner.
    ;; This acts as the redemption mechanism.
    (ft-transfer? dealer-reward-token amount tx-sender CONTRACT-OWNER)
  )
)

;; @desc Allows a customer to transfer points to another user (e.g., a family member).
;; @param amount: The number of points to transfer.
;; @param recipient: The principal address to receive the points.
;; @returns (response bool uint)
(define-public (transfer-points (amount uint) (recipient principal))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (not (is-eq tx-sender recipient)) ERR-SAME-SENDER-RECIPIENT)
    (ft-transfer? dealer-reward-token amount tx-sender recipient)
  )
)

;; =========================================================
;; --- Read-Only Functions (Implementing ft-trait) ---
;; =========================================================

;; @desc Gets the token name.
;; @returns (response (string-ascii 32) uint)
(define-read-only (get-name)
  (ok (var-get token-name))
)

;; @desc Gets the token symbol.
;; @returns (response (string-ascii 10) uint)
(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

;; @desc Gets the token decimals.
;; @returns (response uint uint)
(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

;; @desc Gets the token balance for a given principal.
;; @param who: The principal to check the balance of.
;; @returns (response uint uint)
(define-read-only (get-balance (who principal))
  (ok (ft-get-balance dealer-reward-token who))
)

;; @desc Gets the total supply of the token.
;; @returns (response uint uint)
(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

;; @desc Gets the token's metadata URI.
;; @returns (response (optional (string-ascii 256)) uint)
(define-read-only (get-token-uri)
  (ok (some (var-get token-uri)))
)

;; @desc A wrapper for the standard transfer function to conform to some wallet interfaces.
;; @param amount: The amount to transfer.
;; @param sender: The sender of the tokens.
;; @param recipient: The recipient of the tokens.
;; @returns (response bool uint)
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (not (is-eq sender recipient)) ERR-SAME-SENDER-RECIPIENT)
    (ft-transfer? dealer-reward-token amount sender recipient)
  )
)