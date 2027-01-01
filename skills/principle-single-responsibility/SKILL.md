---
name: principle-single-responsibility
description: "Apply when deciding what belongs in one module, class, or file, or before sharing code between features. Keep together what changes for the same people, and separate what changes for different people."
disable-model-invocation: true
---

# Single Responsibility

A module answers to one group of people: those who would ask for its behavior to change. "It does one thing" is not the test, because anything can be described as one thing.

- **Name who asks.** For each behavior in the module, name the role that would request a change to it (finance, auditors, the platform team). Two roles in one module means a change for one can break the other. Split along that line.
- **Gather as well as separate.** Code that changes for the same role at the same time but sits in many files is the same fault. Bring it together.
- **Check the askers before you share.** Two identical pieces of code with different askers match by coincidence. Keep two copies, so that each can change alone.
- **Count requests, not edits.** A bug fix or a refactor is the programmer's reason to touch the code, not a second responsibility.

If you cannot name two different askers, leave the module whole.
