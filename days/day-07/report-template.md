# Day 7 field report: would a handler use it?

Copy this template, fill it in with your own words, and hand it in as `days/day-07/report.md` in your fork.

Write it for the COO of Meridian Mutual and her claims team. They know claims very well. They did not see your test.

**Rules:**

- Plain words first. Explain a technical term the first time you use it.
- Every number comes from your Day 6 queries or today's worksheet. No guesses.
- Say clearly what is real and what is only a prototype.
- You may use AI to check your understanding. You must be able to explain every sentence without it.

---

# Day 7 Field Report: Would a Handler Use It?

## 1. Summary for the COO

**Conclusion: Change is Recommended.** The prototype demonstrates how ClaimDesk would allow handlers to prioritize and spot issues before claims are approved. Handler feedback indicated that the oldest claims with all details should be processed first and that the amounts must be validated based on the documents. The C-1204 case had an error of ₹14,650 which was left unvalidated by the prototype. There must be validation of documents and supervisor approvals for the first actual version.

## 2. What We Showed

- **Screen 1 – Claims inbox:** Lists claims and prioritizes complete claims on the basis of waiting time.
- **Screen 2 – Claim details:** Lists information related to a claim and compares the amount drafted by the AI with the amount in the original documents.
- **Screen 3 – Approve/Reject and next step:** Illustrates the process of sending a claim for approval by a supervisor or holding it back on the basis of unfinished checks.

The above-mentioned screens represent the prototype. These screens only illustrate the workflow, but do not prove its success in practice.

## 3. What the Handler Corrected

| What she said | The rule for the real version | Test case |
|---|---|---|
| “I would pick C-1204 because all its documents are complete and it has been waiting for 21 hours. It should be handled first.” | Show complete claims in order of waiting time, with the longest-waiting claim first. | C-1204 appears first among the complete claims because it has waited 21 hours. |
| The AI-drafted amount does not match the original bill. | Compare the drafted amount with the original document, flag any difference, and keep the amount unverified until a person checks it. | C-1204: AI draft ₹1,45,000; original bill net payable ₹1,30,350; difference ₹14,650. The prototype flagged the difference and kept the amount unverified. |
| C-1210 is missing the repair estimate, so it should not be approved. | Prevent approval while required documents are missing and show which document is needed. | C-1210 has no repair estimate; approval must remain blocked until the document is received and checked. |

## 4. One Wrong AI Answer

Claim number was **C-1204**. The AI-draft had an amount of **₹1,45,000** that did not match the amount mentioned in the original invoice. The amount in the original invoice was **₹1,30,350**; the difference between the two amounts is **₹14,650**.

The prototype was revised for this scenario to detect any discrepancy and mark the amount as **Unverified** till someone verifies the original document. The actual document will have to verify the document and should not consider the AI-drafted amount as verified evidence.

## 5. The Outcome Statement

Decrease the average total processing time for claim without missing documentation from **193 minutes to a proposed target of 140 minutes by 31 March 2027** without circumventing any steps of document inspection, billing, and supervisor approval.

The proposed target of 140 minutes is not an outcome of measurement but rather an outcome of estimation. The actual reduction needs to be verified through measurement.

## 6. How I Used the AI Coding Tool

- **One thing that it did not get right or forgot about, and how I figured it out:** The AI draft showed ₹1,45,000, despite the fact that the original bill’s net payable amount is ₹1,30,350. I analyzed the AI draft and compared it to the original bill, and I found the ₹14,650 difference. Then, I altered the prototype, so that it would detect this difference and leave the amount unverified.
- **One of the most effective change requests, verbatim:** “For claim C-1204, compare the AI-draft amount of ₹1,45,000 with the original bill’s net payable amount of ₹1,30,350. Flag the ₹14,650 difference, make the amount unverified, and require that a human handler analyze the original bill before approving the amount.”

