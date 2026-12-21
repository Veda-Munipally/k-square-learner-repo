# The New Claim Flow, as a State Machine

A state is where a claim is right now, like the status of a food order: placed, preparing, out for delivery, or delivered.

A move takes a claim from one state to the next. Each move is triggered by a person, plain code, or AI.

## States

Received, Documents incomplete, Ready for assessment, Awaiting supervisor, Approved, Rejected, Paid.

## Moves

| FROM | TO | WHEN | TRIGGERED BY |
|---|---|---|---|
| RECEIVED | Documents incomplete | A required document is missing | CODE / AI |
| RECEIVED | Ready for assessment | All required documents are available | CODE / AI |
| Documents incomplete | Ready for assessment | The customer provides the missing document | CODE |
| Ready for assessment | Approved | Claim amount is not more than ₹1 lakh and is approved by the handler | PERSON |
| Ready for assessment | Awaiting supervisor | Claim amount is more than ₹1 lakh | CODE |
| Awaiting supervisor | Approved | Claim is approved by the supervisor | PERSON |
| Awaiting supervisor | Ready for assessment | The claim is returned by the supervisor for assessment | PERSON |
| Ready for assessment | Rejected | Claim is not covered by the policy | PERSON |
| Approved | Paid | Claim amount is paid by Finance | CODE |

## ONE MOVE THAT MUST NEVER HAPPEN

**Ready for assessment → Paid**

**Reason:** A claim has to go through assessment and approval. Direct move from assessment to payment bypasses the necessary step of claim approval. This step must not be allowed by the system.

**Test carried out:** Claim of ₹50,000 was rejected due to human-triggered attempt to make a direct transition from 'Ready for assessment' to 'Paid'.

**Rule of safety:** Only those transitions that have been explicitly permitted will be allowed. All other transitions that have not been specified in the state machine need to be rejected.