---
title: Reviewing and accepting a decision
intro: What to check in a proposed ADR, and how to accept it, ask for changes or turn it down.
---
When the agent finishes an architecture decision record (ADR), it opens a
pull request and stops. The decision is now **proposed**. It becomes
**accepted** only when a person merges that pull request. The agent never
merges an ADR, even when it is allowed to merge everything else.

## What the agent gives you

- a link to the ADR as it stands on its branch;
- the pull request;
- the record of the review rounds, which shows what a separate reviewing
  agent found in each draft and how it was resolved;
- anything escalated to you, each with the reason it needs your answer.

The review has finished before you are asked. You are not being asked to
proofread a first draft.

## What to check

- **The question.** The title is the question the ADR answers. Is it the
  question you meant?
- **The decision.** Does it say what you would have decided? Is it clear
  enough that someone could plan the work from it without coming back to
  ask?
- **The alternatives.** Are the options you care about listed, with a
  fair reason for turning each down?
- **The consequences.** Can you live with what it says the decision
  costs?
- **The escalations.** Answer each one.

## Your three choices

**Accept.** Merge the pull request. The merge commit records who accepted
the decision and when. There is no status to set.

**Ask for changes.** Say what you want changed, in the pull request or to
the agent. The agent records your request word for word in the branch's
history, revises the ADR, runs the review again and asks you once more.
Your request takes precedence over anything the agent decided earlier.

**Turn it down.** Close the pull request without merging. The ADR never
reaches the trunk.

## Changing an accepted decision later

An accepted ADR is changed in place, on a new branch, not replaced by a
new file. The agent finds everything that was built from the old version
and, for each, either updates it, confirms it is still right, or records
why updating it has to wait. That branch is also a decision, so it comes
back to you to merge. A decision reversed outright is deleted the same
way, on a branch that you merge.
