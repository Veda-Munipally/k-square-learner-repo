# Day 8 Field Report: Meridian's Systems

## 1. Summary for the COO

The claims team uses four systems to check claims, customer details, policy coverage and premium payments. ClaimDesk provides claim information, CustomerHub provides customer contact details, PolicyMaster provides policy information, and Finance supplies a file of premium payments. I tested these connections using the provided Python programs and inspected the Finance CSV file. I found three differences between the IT guide and the results: the Finance amount unit, a policy start date, and the PolicyMaster request limit. **Before we build, we should confirm these differences with the system owners so the claims process does not use incorrect amounts, dates or incomplete policy checks.**

## 2. The four systems, in one line each

- **ClaimDesk:** Provides claim details and current claim status through an API (a way for programs to request information from another system); `pull_claim.py` returned claim details and statuses.
- **CustomerHub:** Provides customer contact details and a copied policy start date; `pull_claim.py` returned customer information, but the date for C-1208 did not match PolicyMaster.
- **PolicyMaster:** Provides policy details, including start dates, coverage and waiting periods; `pull_claim.py` retrieved policy information, while `check_limit.py` received HTTP 429 errors after ten successful calls.
- **Finance file from FinPay:** Provides premium payment records in a CSV file (a table stored as text); the row inspected in `premiums_paid_2026-12-22.csv` contained an amount that did not match the guide's stated unit.

## 3. The three mismatches, and why they matter for claims

**Mismatch 1 — Finance amount**

- **Guide says:** The Finance CSV `amount` is in rupees.
- **What I saw:** `python3 pull_claim.py C-1204` displayed a premium of Rs 18,450. The command `grep MM-POL-23310 finance-drop/premiums_paid_2026-12-22.csv` showed the raw amount `1845000`. Dividing this value by 100 gives Rs 18,450, suggesting that the raw amount is in paise rather than rupees.
- **Why it matters:** Treating the raw value as rupees could overstate the premium by 100 times and lead to incorrect payment checks.

**Mismatch 2 — Policy start date**

- **Guide says:** CustomerHub's policy start date is copied from PolicyMaster and kept in sync. PolicyMaster is the trusted source for policy information.
- **What I saw:** `python3 pull_claim.py C-1208` showed `2021-10-01` in CustomerHub and `01/10/2026` in PolicyMaster for policy `MM-POL-28807`. These represent 1 October 2021 and 1 October 2026, respectively.
- **Why it matters:** Using the wrong start date could lead to an incorrect decision about policy eligibility or waiting periods.

**Mismatch 3 — PolicyMaster request limit**

- **Guide says:** PolicyMaster allows 60 calls per minute across all users.
- **What I saw:** `python3 check_limit.py`, repeated with approximately five minutes between runs, returned successful responses for calls 1–10 and HTTP 429 errors for calls 11–15 in each run. HTTP 429 means the system refused a request because of a request limit or related restriction.
- **Why it matters:** A program expecting to make 60 calls per minute could encounter errors much earlier than expected, interrupting policy checks and delaying claim assessments. The tests do not establish the exact limit or its cause.

## 4. Trusted sources

The IT guide identifies **PolicyMaster as the trusted source for policy information**, including the policy start date. CustomerHub's date is a copied value and should not be assumed to be correct when it conflicts with PolicyMaster.

For claim C-1208, the two systems returned different start dates for policy `MM-POL-28807`. If we relied on CustomerHub without checking the conflict, we could assess eligibility or waiting periods using the wrong date. The discrepancy needs confirmation from the policy owner or IT before a final decision is made based on the disputed date.

## 5. What we still need from IT

1. **Finance:** Confirm whether the CSV `amount` field is stored in paise or rupees, and how the value should be converted before payment checks.
2. **CustomerHub and PolicyMaster:** Investigate why the start dates differ for policy `MM-POL-28807` and confirm the correct date and the process for keeping copied dates up to date.
3. **PolicyMaster:** Confirm the actual request limit, whether it is shared across users, and how programs should safely respond to HTTP 429 errors.

Until these points are confirmed, we should not assume the amount unit, copied policy date or request limit matches the guide. The findings and questions have been prepared for Farhan Ali, the IT Manager, without assuming that the cause of any mismatch is already known.
