# Decision: what we will solve for Meridian Mutual

Write this for the COO. Short and plain. Every number comes from your queries.

1. **The business problem, in one sentence:**
Meridian Mutual spends too much time waiting for claims to move through the process, especially when documents are missing, and repeats work that could be simplified.
2. **Today (the baseline, from the log):**
   - A claim without missing documents (query 4) takes 193 minutes in total, of which 77 minutes are work and 116 minutes are waiting.
   - The longest wait on such a claim is before sent back by supervisor (about 46.2 minutes). Ignore Document check here: its average is pulled up by the missing-documents loop (query 5).
   - 44 of 200 claims went round the missing-documents loop, and took about 64.5 hours each.
   - The supervisor signed 166 claims of Rs 1 lakh or less, which the procedure says do not need a supervisor.
3. **The new process (to-be), in 3 to 5 lines:** 
- Remove the separate Data entry step to reduce repeated work.
- Use plain code to apply the Rs 1 lakh threshold and skip unnecessary supervisor approval and send-back steps for eligible claims.
- Use AI to summarize claim details, identify missing documents, and flag issues for the handler.
- Keep claim decisions with a person. AI must not approve or reject claims.
- Test the new process with real claims and check that removing steps does not create new delays or errors.
4. **How we will know it worked:** 
Measure the average total time per claim without missing-documents requests again. The baseline is 193 minutes, and the query 8 simulation estimates 111 minutes after the proposed changes — a projected 42% reduction. This is an estimate, not a proven result; we must measure actual performance after the change.
