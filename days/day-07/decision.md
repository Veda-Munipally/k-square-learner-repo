# Decision: commit, change or stop

Write this for the COO. She has five minutes. Start with the answer.

1. **My recommendation (one word: commit, change or stop), and the reason in one sentence:**
Change — Try out the prototype with actual claim handlers rather than implementing it without testing, since the revised C-1204 test passed, but the process still needs to be validated.

2. **What the handler showed us:** 
Two things that work well:

The claims inbox gives priority to claims that are fully filled out and have been waiting the longest for processing.

The revised C-1204 form highlights the difference of ₹14,650 between the AI draft and the hospital bill as being unresolved.

One thing that must be changed first:

The system must ensure that claims above ₹1 lakh are referred to the supervisor, and that those lacking necessary documents are not approved.

3. **Three checks before we spend money** (answer each in one line, or write who you would ask)
Is faster claims processing one of the top five priorities of the company? Verify this against the business priorities of Meridian Mutual from the COO.

Can the COO make the necessary approvals? Check from the COO who is authorized to approve the supervisor policy as well as process changes.

Are we addressing the real bottleneck? Day 6 takes 193 minutes for processing each claim without missing documents, with 135 minutes of work plus wait time after implementing the process change; verify the ratio of work vs. wait from the Day 6 log before investment.
4. **The outcome statement.** Fill in: Reduce the average total processing time from 193 minutes to 135 minutes for claims without missing documents by 31 March 2027, without bypassing required document checks, bill verification, or supervisor approval rules.

Cut down the processing time of claims without missing documents from 193 minutes to 140 minutes for claims without missing documents by 31st March 2027 without overlooking the requirement of checking for documents, verifying the bill, and gaining supervisor’s approval.

5. **What the first real version must do:** 
Prepare for assessment claims in waiting time order, starting from the oldest completed claim.

AI-identified amounts should be compared to the original customer documents, and any errors noted while the amounts should remain unverified until verification by human personnel.

Ensure that there is no approval when the required documentation is missing, and all claims above ₹1 lakh should go through supervisor approval.

6. **What is not built yet:** 
Although the prototype shows how the screens will work and what process looks like, it doesn’t mean that the process works for the real cases, for the company databases and for the real claim handlers. The prototype shows AI draft generation and discrepancies warning, but not that it is a reliable process for verification of the documents. The process needs validation before deployment.
