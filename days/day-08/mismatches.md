# Where the IT guide and the systems do not match

The IT guide has three mistakes. We found the first one together in class. Find the other two this afternoon.

For each one, write what the guide says, what you saw (with the command you ran), and what would go wrong if we trusted the guide.

## Mismatch 1: The Finance amount

- **The guide says:** The Finance CSV `amount` is in rupees.
- **What I saw (and the command):** I ran `python3 pull_claim.py C-1204`. The program displayed a premium of Rs 18,450, while the CSV row for policy `MM-POL-23310` contained `1845000`. The row was checked using `grep MM-POL-23310 finance-drop/premiums_paid_2026-12-22.csv`. Dividing the raw amount by 100 gives Rs 18,450, indicating that the value is stored in paise rather than rupees.
- **What would go wrong if we trusted the guide:** The program could treat 1,845,000 as rupees instead of paise, overstating the premium by 100 times and causing incorrect financial checks.

## Mismatch 2: Policy start dates do not match

- **System:** CustomerHub and PolicyMaster.
- **The guide says:** CustomerHub's `policy_start` is copied from PolicyMaster and IT keeps the two dates in sync. Both systems should show the same start date. PolicyMaster is the trusted source for policy information.
- **What I saw (and the command):** I ran `python3 pull_claim.py C-1208` for policy `MM-POL-28807`, belonging to Sneha Kulkarni. CustomerHub showed `2021-10-01`, while PolicyMaster showed `01/10/2026`. These dates mean 1 October 2021 and 1 October 2026, a difference of five years.
- **What would go wrong if we trusted the guide:** We might assume either date is interchangeable and make an incorrect decision about policy eligibility or waiting periods. The discrepancy should be confirmed with IT, using PolicyMaster as the documented trusted source for policy information.


## Mismatch 3

- **System:** PolicyMaster.
- **The guide says:** PolicyMaster allows 60 calls per minute across all users.
- **What I saw (and the command):** I ran `python3 check_limit.py` multiple times, waiting approximately five minutes between runs. Every run returned successful responses for calls 1–10, followed by HTTP 429 (`TOO MANY CALLS. TRY LATER.`) for calls 11–15. Each run reported 10 calls answered and 5 refused in less than one minute.
- **What would go wrong if we trusted the guide:** A program designed to make up to 60 requests per minute could repeatedly receive HTTP 429 errors after only 10 successful requests in a test run. This could interrupt policy lookups and delay claim assessments. The observed behavior should be confirmed with IT, including whether other users share the limit or another restriction is in place.