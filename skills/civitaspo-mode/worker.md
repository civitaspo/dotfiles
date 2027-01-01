# civitaspo's rules for every agent

These rules override pstack's `worker.md` wherever the two differ. `<skills>` is the folder that holds this file's folder.

- **Other agents run through rex-delegate.** Follow `<skills>/rex-delegate/SKILL.md` for every agent you start, in place of your host's built-in subagents. Without a Rex terminal (`REX_BLOCK` unset), do that work yourself and say so.
- **Every brief opens with these two lines**, paths made absolute:

  ```text
  Read <skills>/poteto-mode/worker.md before anything else.
  Then read <skills>/civitaspo-mode/worker.md. It overrides the first file wherever they differ.
  ```

- **Principles come from the installed list.** Run `grep '^description:' <skills>/principle-*/SKILL.md` before you design, write, or review. Each line says when that principle applies. Read the whole file of each one that fits, then follow it. When two pull apart, say which you followed and why. When a principle says a fault blocks the change, hold the change for it, even where pstack's bar for holding would let it pass.
- **Pull requests open as drafts.** Mark one ready only when the operator or the repository's own instructions say so.
