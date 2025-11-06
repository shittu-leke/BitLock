# 🧱 BitLock Protocol

**Transform idle Bitcoin into productive, yield-generating capital via trustless collateralization on Stacks.**

---

## 📘 Overview

**BitLock** is a decentralized collateralized lending protocol built on **Stacks**, enabling Bitcoin holders to mint stablecoin liquidity without selling their BTC.
By locking BTC as collateral, users can access stablecoins while maintaining price exposure to Bitcoin — all secured through Clarity smart contracts and algorithmic risk management.

The protocol provides institutional-grade security, fully on-chain transparency, and automated liquidation safeguards to ensure system solvency.

---

## ⚙️ System Overview

BitLock consists of several key functional layers:

| Layer                           | Description                                                                                                      |
| ------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| **User Layer**                  | Provides borrower interactions: deposit BTC, request loans, and repay positions.                                 |
| **Collateral Management Layer** | Manages collateral deposits, BTC valuation, and total system collateral metrics.                                 |
| **Loan Engine**                 | Handles loan creation, interest accrual, and repayment logic.                                                    |
| **Oracle Layer**                | Provides secure BTC and STX price feeds for collateral ratio computations.                                       |
| **Risk & Liquidation Layer**    | Continuously monitors positions and triggers automatic liquidation when collateral ratios fall below thresholds. |
| **Admin & Governance Layer**    | Allows protocol initialization, parameter updates, and oracle management by authorized entities.                 |

---

## 🧩 Contract Architecture

### 1. **Initialization and Configuration**

* **`initialize-platform`**: One-time platform bootstrap.
* **`update-collateral-ratio`**: Adjusts the minimum collateralization requirement.
* **`update-liquidation-threshold`**: Sets liquidation trigger levels.
* **`update-price-feed`**: Admin updates BTC/STX price feeds (until oracle integration).

**Core Config Variables**

| Variable                   | Description                                     | Default |
| -------------------------- | ----------------------------------------------- | ------- |
| `platform-initialized`     | Indicates if the protocol is live               | `false` |
| `minimum-collateral-ratio` | Minimum ratio between collateral and loan value | `150%`  |
| `liquidation-threshold`    | Trigger ratio for liquidation                   | `120%`  |
| `platform-fee-rate`        | Fee percentage applied to loan operations       | `1%`    |

---

### 2. **Collateral and Loan Management**

#### **Deposit Collateral**

```clarity
(deposit-collateral (amount uint))
```

Records BTC deposits and updates protocol metrics.

#### **Request Loan**

```clarity
(request-loan (collateral uint) (loan-amount uint))
```

Creates a new loan position if collateral value meets the required ratio.

* Calculates BTC value from oracle feed.
* Checks against `minimum-collateral-ratio`.
* Issues a unique `loan-id` and records the loan in `loans` and `user-loans` maps.

#### **Repay Loan**

```clarity
(repay-loan (loan-id uint) (amount uint))
```

Allows borrowers to fully repay principal plus accrued interest and unlock collateral.

---

### 3. **Risk & Liquidation Engine**

**Automatic Position Health Monitoring**

Each loan maintains a collateral ratio derived as:

```
ratio = (collateral_value / loan_value) * 100
```

If the ratio falls below the liquidation threshold, the system automatically executes:

```clarity
(check-liquidation (loan-id uint))
```

which invokes:

```clarity
(liquidate-position (loan-id uint))
```

— marking the position as `liquidated` and reclaiming collateral.

---

### 4. **Oracle & Pricing System**

**Map:**

```clarity
(collateral-prices {asset: (string-ascii 3)} {price: uint})
```

Provides on-chain access to trusted BTC and STX prices for ratio computation.
The admin currently maintains this data, with a future roadmap for decentralized oracle integration.

---

### 5. **Data Structures**

| Map / Var                | Purpose                                                                                 |
| ------------------------ | --------------------------------------------------------------------------------------- |
| **`loans`**              | Stores loan details: borrower, collateral, loan amount, rate, block height, and status. |
| **`user-loans`**         | Tracks active loans per user (up to 10 per account).                                    |
| **`collateral-prices`**  | Stores oracle-supplied price data for BTC and STX.                                      |
| **`total-btc-locked`**   | Aggregates total BTC collateral across the protocol.                                    |
| **`total-loans-issued`** | Tracks loan issuance count for unique loan IDs.                                         |

---

## 🔄 (Optional) Data Flow Overview

```text
[ User Wallet ] 
     │
     ▼
[ deposit-collateral ]
     │
     ▼
[ request-loan ]
     │
     ├── Fetch BTC price from oracle
     ├── Compute collateral ratio
     ├── Create loan record
     ▼
[ Active Loan ]
     │
     ├── Interest accrues per block
     ├── Health monitored by check-liquidation
     ▼
[ repay-loan ] or [ liquidate-position ]
     │
     ▼
[ Update metrics / release collateral ]
```

---

## 🔐 Security & Risk Controls

* **Immutable Loan Records**: Loan states (`active`, `repaid`, `liquidated`) enforce strict transition rules.
* **Collateral Ratio Enforcement**: Borrowing only permitted when collateral meets or exceeds system ratio.
* **Automated Liquidation**: Prevents under-collateralized debt exposure.
* **Oracle Validation**: All prices validated via `is-valid-price` and asset type checks.
* **Strict Authorization**: Only `CONTRACT-OWNER` can adjust parameters or oracle values.

---

## 🚀 Future Enhancements

* Integration with **Stacks sBTC** for trust-minimized Bitcoin locking.
* Multi-asset collateral support (STX, sUSDT).
* Decentralized oracle integration.
* Dynamic interest rate modeling and fee-sharing governance module.

---

## 🧭 Developer Notes

### Deployment

Ensure the following steps before deployment:

1. Deploy contract with correct owner context.
2. Call `(initialize-platform)` to activate.
3. Set oracle feeds using `(update-price-feed ...)`.
4. Test with simulated loan requests and repayments.

### Testing

* Test boundary ratios (below/above collateral thresholds).
* Verify loan life cycle: `deposit → borrow → repay → close`.
* Validate liquidation execution logic using synthetic price drops.
