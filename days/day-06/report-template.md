# Field Report for Day 6: Time Taken in a Meridian Claim and Change Required

**Prepared for:** COO & Claims Team, Meridian Mutual  
**Project:** K-Square FDE Training Day 6

---

## 1. Summary for the COO

From the data, we learn that a claim together with all the paperwork in it requires an average of 193 minutes to process which is 77 minutes of work and 116 minutes of waiting. The main areas where time can be saved are reduction of redundant data entry and elimination of unneeded supervisor’s approval of claims. The supervisor approved 166 claims whose value was ₹1 lakh or less without any need for such action since the procedure does not require the approval of these claims. The changes proposed may save time up to 111 minutes which is about 42% of the current time.

## 2. The Numbers

### 2.1 Claims with all documents - Query 4

- **Total average time:** 193 minutes.
- **Total actual work time:** 77 minutes.
- **Total time spent waiting:** 116 minutes.
- **Waiting time percentage:** 60%.

### 2.2 Claims with issues - Query 5

- **Normal claims (144):** 3.1 hours on average.
- **Claims with missing documents (44):** 64.5 hours on average.
- **Claims returned by supervisor (12):** 4.4 hours on average.

### 2.3 Supervisor approvals - Query 6

Supervisor approval is needed for claims above ₹1 lakh. But 166 claims of ₹1 lakh or less still received a supervisor's signature. Implementation of existing rules would help avoid such waste of time.

### 2.4 Duplicative data entry - Query 7

Handlers spent 56 hours in November entering data that was already submitted by clients in the online form.

### 2.5 Proposed improvements - Query 8

Omitting duplicative data entry and unnecessary supervisor approvals could bring the average claim processing time down from 193 minutes to 111 minutes – an estimated improvement of 42%.

**An honest limitation:** These improvements are estimates. Waiting time may not go away even with removal of the unnecessary actions.

## 3. The New Flow as Code

I defined a Python flow consisting of seven states: Received, Documents incomplete, Ready for assessment, Awaiting supervisor, Approved, Rejected and Paid. I defined the transitions and who triggers each one.

**Test I introduced:** I checked if it was possible to make a claim transition from Ready for assessment to Paid by a human for a claim amounting to ₹50,000. It should be rejected as the claim didn't perform all necessary actions to get to the Paid state.

It is more secure to list all possible transitions than to list the forbidden ones since the transition is always denied if it wasn't explicitly allowed. This is known as default-deny.

All 15 workflow tests were passed.

AI can help in reviewing documents, but it cannot approve, reject or pay claims independently.

## 4. Findings From the AI Test

The claim documents files 02, 08, and 10 were run through the AI model on Google AI Studio using Gemini.

### File 02 - Motor Claim

The AI estimated total claim amount as ₹56,300 and picked the ₹52,300 garage estimate. Also, the AI picked up on the missing FIR, missing receipt of ₹4,000 first-aid expense and possible discrepancy with repair details.

### File 08 - Health Claim

The AI model found the ₹3,40,000 claim and a possible two-year waiting period required for joint replacement surgery. However, the missing final bill means that the claimed amount could not be validated.

### File 10 - Property Claim

The AI model found the ₹2,10,000 claim, the missing repair estimate, and the manipulation attempt in the customer's email.

### Improvement in the System Instruction

> "Where the final bill/invoice or supporting document is missing, clearly mark the claimed amount as unverified. Ask for the missing evidence and never take the claimed amount as a bill amount."

### Did my change help?

Yes. When I re-tested file 08, the model marked the amount as unverified and requested the missing evidence while returning a null bill amount.

### What else does the handler need to examine?

A handler needs to check the original documents, invoices, policy terms, waiting periods and missing information. Also, any suspicious details need to be checked. The AI output is just a suggestion; critical decisions regarding claims need to be made by authorized humans.

## 5. How I Used AI

### The most helpful question I asked and what I found out

Why eliminating one step may not eliminate all waiting time before it. I found out that claims can still queue due to workload, staff availability or waiting for the next step to start.

### One thing AI said that I verified myself

I verified the percentage reduction from 193 minutes to 111 minutes:

\[
\frac{193-111}{193}\times100 \approx 42.5\%
\]

This verifies the estimation of an approximate reduction of 42%.

## Final Recommendation

Meridian Mutual Insurance Company should first reduce the repetitive data entry and follow the existing supervisor approval procedures. These measures will allow improving the processing time without using AI. AI can help in checking documents and missing information; however, decisions about claims have to be made by people.