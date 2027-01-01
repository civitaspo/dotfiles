---
name: principle-open-closed
description: "Apply when adding another variant of something that exists (a provider, format, event type, or rule), or when one change forces the same kind of edit in many places. Make the next variant an addition, and only for variation that is real."
disable-model-invocation: true
---

# Open-Closed

When behavior changes in an expected way, the change should be new code plus little or no edit to old code.

- **Choose the change to close against.** No program is closed against every change. Pick a variation that has already happened or that a requirement states. For anything else, write the direct code and wait for the second case.
- **Put the varying part in one place.** Find every branch that asks "which kind is it?". Move the answers behind one interface, table, or registry.
- **Point dependencies at the stable part.** Variants know the core. The core names no variant.
- **Edit freely when the code is wrong.** Closed means callers and sibling variants stay untouched when a variant arrives. Fixes and reshaping are still normal work.

Test: add an imaginary next variant and count the existing files you would edit. One registration line passes. The same branch in several files fails.
