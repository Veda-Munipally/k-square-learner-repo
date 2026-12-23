# Feedback log: what the handler taught us

One row for each stop, surprise or correction. Write it in the handler's own words first, then turn it into a rule.

**Handler played by:** an AI chat, using the handler card   **Version tested:** my own

| # | Claim and screen | What she did or said (her words) | The rule for the real version | Test case: open, do, must happen |
|---|---|---|---|---|
| Example | C-1210, decision | "It lets me approve without an estimate?" | While a document is missing, no one can approve | Open C-1210, go to the decision screen. There is no Approve button |
| 1 | Inbox | "Which one has waited longest? I would have to open all ten." | Ready claims come first, with the longest wait on top | Open the inbox. C-1204 (21 hours) is first |
| 2 | C-1204, AI summary | "Where is the hospital bill? I never trust a summary without the bill." | Both amounts and the documents are on the same screen | Open C-1204. The bill, Rs 1,30,350, can be read without another click |
| 3 | C-1210, decision | "It let me approve Rs 2,10,000? Without an estimate?" | The status of a claim decides which buttons appear | Open C-1210, go to the decision. There is no Approve button |
| 4 | C-1208, AI summary | "The policy is seven weeks old. Why is that at the bottom?" | The points to check are shown first, above the amounts | Open C-1208. "Please check first", with the waiting period, is above the amounts |

**The wrong AI answer she found, and what the real version will do about it:** on C-1204 the AI wrote Rs 1,45,000 as the bill amount. The bill says Rs 1,30,350. The real version will add up the bill lines with plain code, compare the total with the AI's number, and still ask a person to check.

**The one change I made (Job D), and the result of my test case:** on the summary, the points to check moved above the amounts. I opened C-1208: "Please check first", with the waiting period, is above the amounts. Test passed.
