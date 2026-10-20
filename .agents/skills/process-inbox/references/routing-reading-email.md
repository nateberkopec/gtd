# Reading and Email Routing

### Read/Review

After the user accepts a read/review disposition, use the `read-review` skill to save the article or hosted document to the Read/review service. Complete or delete the originating capture only after the skill verifies durable queue presence and returns the Read/review service's canonical item ID. If the write is uncertain, leave the capture in place and do not retry without user approval.

For a downloaded document, prefer its original public URL and let `read-review` check supported inputs. If the configured service cannot import it, ask whether to retain it as reference or supply a supported source. Remove local duplicates only when deletion was explicitly accepted. The Read/review service is the sole reading queue; do not create a parallel filesystem queue.

When asked to inspect or manage saved reading material, use the `read-review` skill. This adds no mandatory inbox or weekly-review step. Follow its pagination, processing-state, exact-ID, field-preservation, and mutation-verification rules.

### Email

Use the `email` skill to fetch complete inventories of all configured inbox-processing folders. Classify from sender, subject, date, and preview when those make the disposition obvious. Read an exact message only when the disposition depends on its contents.

Archive, trash, or move only after an explicit accepted disposition. Propose blackholing when that sender or email category will never require human action, especially recurring promotional email. This trains future messages out of the review queues; do not use it for messages that might occasionally require a decision or response. Follow the skill's exact-ID, destination-resolution, and mutation-verification rules.
