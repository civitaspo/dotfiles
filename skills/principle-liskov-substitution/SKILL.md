---
name: principle-liskov-substitution
description: "Apply when writing a second implementation of an interface, a subclass, a wrapper, or a test fake, or when a caller checks which implementation it got. Every implementation must keep the promises the caller relies on."
disable-model-invocation: true
---

# Liskov Substitution

A caller that works with an interface must work with every implementation of it, without knowing which one it has. This covers duck types, adapters, and test fakes as much as subclasses.

- **Require no more.** Accept every input and state the interface accepts.
- **Promise no less.** Return what the interface promises, including units, ordering, and what "empty" means.
- **Signal only declared errors.** A caller cannot handle an error the interface never mentioned.
- **Keep what never changes.** If the interface rules out a state change (immutable, append-only, only moves forward), the implementation rules it out too.

Signs of a break: a type check on the implementation in the caller, a method that throws "not supported", a method that silently does nothing. Narrow the interface to what every implementation can keep, or stop claiming the interface. A special case in the caller only spreads the break.

Run one shared set of contract tests against every implementation, fakes included.
