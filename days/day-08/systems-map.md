# Meridian's systems map

## ClaimDesk

- **What it holds:** Claim ID, customer ID, policy number, claim type, claimed amount, incident date, received date and claim status.
- **Trusted source for:** Claims and their current status.
- **Owner (who says yes to access):** Claims Operations. The IT team is the technical contact.
- **How we connect (ladder step and how):** Step 1 — Official API. Use the JSON API, `GET /claims` to list claims and `GET /claims/{claim_id}` to retrieve one claim. I tested this through `pull_claim.py`.
- **How fresh is the data:** The claim information is available through the API. Claim status is updated manually by handlers. I did not independently measure the update delay.
- **Does the IT guide match what you saw?** The tested claim details and statuses were returned by the API. For example, C-1202 and C-1205 returned `Documents incomplete`, and the policy check correctly stopped them. No mismatch was established for ClaimDesk in these tests.
- **Exit plan:** If the API stops responding or its format changes, stop relying on the failed result, record the error and contact the IT team. Resume after the connection is checked and tested.

## CustomerHub

- **What it holds:** Customer details, including name, city, phone number, customer date and policy details with a copied policy start date.
- **Trusted source for:** Customer contact details.
- **Owner (who says yes to access):** Sales and Service.
- **How we connect (ladder step and how):** Step 1 — Official API. Use `GET /customers/{customer_id}`, which returns JSON. I tested the customer lookup through `pull_claim.py`.
- **How fresh is the data:** The guide says the policy start date is copied from PolicyMaster and kept up to date by IT, but my C-1208 test showed a disagreement. The exact update delay is not documented.
- **Does the IT guide match what you saw?** No. For C-1208, CustomerHub showed `2021-10-01`, while PolicyMaster showed `01/10/2026`. The guide says these dates should match.
- **Exit plan:** Do not silently rely on the conflicting copied date. Record the discrepancy and ask IT to investigate the copy/update process. Use the documented trusted source for policy information while awaiting confirmation.

## PolicyMaster

- **What it holds:** Policy number, holder, product, status, start date, sum insured, members covered and waiting periods.
- **Trusted source for:** Policy details and coverage.
- **Owner (who says yes to access):** Underwriting. The technical contact is Raghav Iyer.
- **How we connect (ladder step and how):** Step 1 — Official API/web service. Use `GET /policy?no={policy_no}`, which returns XML. I tested this through `pull_claim.py` and `check_limit.py`.
- **How fresh is the data:** The guide identifies PolicyMaster as the policy system, but does not state an update schedule. I did not independently measure data freshness.
- **Does the IT guide match what you saw?** The guide identifies PolicyMaster as the trusted source for policy information. However, the documented limit of 60 calls per minute needs investigation: repeated runs of `check_limit.py` answered calls 1–10 and refused calls 11–15 with HTTP 429. These tests suggest a lower effective limit under the observed conditions, but do not establish the exact limit.
- **Exit plan:** Avoid repeated retries when HTTP 429 occurs. Record the error, pause requests and contact the technical owner to confirm the limit and safe retry behavior. Do not write to PolicyMaster.

## Finance file (from FinPay)

- **What it holds:** Premium payments received during the policy year, with policy number, period, amount, payment date and receipt number.
- **Trusted source for:** Money received.
- **Owner (who says yes to access):** Finance.
- **How we connect (ladder step and how):** Step 3 — File drop. FinPay places a CSV file in `finance-drop` every night at 2 am. I inspected the CSV and used `pull_claim.py` to read the premium rows.
- **How fresh is the data:** According to the guide, the file is complete for the previous day. Payments made today appear in the next day's file.
- **Does the IT guide match what you saw?** Not fully. The guide says amounts are in rupees, but the row for policy `MM-POL-23310` contained `1845000`, while the program displayed Rs 18,450 after dividing by 100. This suggests the raw amount is in paise and should be confirmed with Finance before relying on the conversion.
- **Exit plan:** If the file is missing, stale or has changed columns, do not assume premiums are unpaid. Check the file date and format, retain the error details and contact Finance. Confirm the amount unit before using payment values in decisions.

---

## The decision: one trusted source for each piece of data

| Piece of data | Trusted source | Why |
|---|---|---|
| Claim status | ClaimDesk | The IT guide identifies ClaimDesk as the trusted source for claims and their status. |
| Customer's phone | CustomerHub | The IT guide identifies CustomerHub as the trusted source for customer contact details. |
| Policy start date | PolicyMaster | The IT guide identifies PolicyMaster as the trusted source for policies and what they cover. The C-1208 test revealed a conflict that requires IT investigation. |
| Premium paid | Finance file from FinPay | The IT guide identifies the Finance file as the trusted source for money received. The amount unit needs confirmation. |

