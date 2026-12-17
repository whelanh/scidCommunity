---
name: tcl-comments
description: Four short rules for comments in scidCommunity's Tcl code, and how to check them in a review. Use whenever you write, change or review Tcl code in this repository, even when the task does not mention comments.
---

# Comments in Tcl code

These rules apply to the comments you write or change while working on the
code anyway. Do not start a pass to add comments, do not ask a contributor
for missing ones, and leave existing comments that are still true as they are.

## The four rules

1. **Say what the code doesn't show**: a global filled in elsewhere, a side
   effect, the reason behind a choice. If the code is already clear, no
   comment is needed.
2. **Don't copy into a comment a value that is set elsewhere in the code**
   (a number, a default, the items of a list, how many there are). Name where
   it lives: "waits `TIMEOUT_MS`" stays true when the timeout changes, "waits
   5 seconds" doesn't.
3. **Put a proc's comment right above its `proc` line**, with no blank line
   between. That is the text the Tcl language server shows to whoever calls
   the proc.
4. **If your change makes a comment false, correct it** in the same pull
   request. Look beyond the proc you changed: when you touch a list or a
   constant, search for comments elsewhere that describe it.

## When writing

Read the proc's body, and the procs it calls where the comment depends on
them, before stating what it does. Never rely on an existing comment for how
the code behaves: the code decides.

## When reviewing

1. Take the comments the diff adds or changes, and the existing comments of
   the procs it changes. Compare each statement with the code.
2. For each list or constant the diff touches, search the repository for
   comments that describe it, by its name and by what it holds.
3. A false comment is worth fixing. A missing one is not a finding, unless
   its absence has already caused a bug: then document that proc and add a
   test for the bug.

Reading the code is enough: do not write tests just to check a comment.

The studies and trials behind these rules are in
[Discussion #715](https://github.com/whelanh/scidCommunity/discussions/715).
