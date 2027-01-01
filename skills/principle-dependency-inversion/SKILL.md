---
name: principle-dependency-inversion
description: "Apply when business logic is about to import a database, SDK, framework, or network client, or when deciding where an interface lives. Point dependencies from details toward policy, and only across boundaries that earn it."
disable-model-invocation: true
---

# Dependency Inversion

Policy is the reason the program exists. Details are how it stores, sends, and displays. Details depend on policy, never the reverse.

- **Try data first.** If policy can take plain values and return plain values, it needs no interface. Let the outer layer do the reading and writing.
- **Write the interface in policy's words.** `saveInvoice(invoice)`, not `putItem(table, item)`. Keep it beside the policy that uses it. The adapter imports it.
- **Keep vendor types out.** Passing a vendor client through a constructor is injection, not inversion. Policy still depends on the vendor.
- **Connect the pieces in one place.** The entry point picks the concrete implementations. Nothing else constructs them.

Invert at a real boundary: I/O, a vendor, another team's system, or a second implementation that exists. Inside a boundary, call the code directly. An interface with one implementation and no boundary is a layer to remove.

Test: read the imports of the policy module. They should name only the domain and the standard library.
