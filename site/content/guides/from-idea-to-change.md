---
title: From an idea to a change
intro: Follow one piece of work through discovery, decision, plan and implementation, and see where you come in.
---
myelin moves work through four stages. Each stage produces a written
artefact that settles the questions for the next, so the later stages
need less judgement. Your effort goes in at the start; the agent does
more on its own as the work moves on.

| Stage | Skill | Artefact | Where it lives |
| --- | --- | --- | --- |
| Work out what you want | `facilitated-discovery` | a discovery note, if you are not ready to decide | `docs/discovery/` |
| Decide | `adr` | an architecture decision record (ADR) | `docs/adr/` |
| Plan | `plans` | an ordered list of steps | `plans/` |
| Build | `test-first-workflow` or `skill-forge` | the change itself | wherever it belongs |

Underneath all four, the `git-workflow` skill gives each artefact its own
branch and lands it.

## 1. Discovery: work out what you want

Start here when you have a problem or an intention but not yet a
decision. Tell the agent you want to think something through. It runs a
structured conversation: it asks about the problem, what matters to you
and what constraints apply, and it lays out concrete options when that
would help. It does not push you towards an answer.

The conversation ends one of two ways:

- **You are ready to decide.** The agent goes on to write an ADR.
- **You need more time.** The agent writes a discovery note in
  `docs/discovery/` recording the thinking so far, so that you, or
  someone else, can pick it up later without starting again.

If you already know what you want, skip this stage and ask the agent to
record the decision.

## 2. Decision: the ADR

An ADR says what was decided and why: the context, the decision, the
alternatives that were turned down and the consequences. Its title is
the question it answers, such as *"Where do captured ideas live?"*.

Before you see it, the agent has the draft reviewed by a separate agent,
in rounds, and fixes what the review finds. Anything the reviewer and the
drafter cannot settle between them is escalated to you with a reason.

The agent then opens a pull request and stops. **Merging the pull request
is how you accept the decision.** Nothing else marks an ADR as accepted:
an ADR on its own branch is proposed, and an ADR on the trunk is
accepted. See [Reviewing and accepting a decision](../reviewing-a-decision/)
for what to look for.

## 3. Plan: the steps

Once an ADR is accepted, the agent writes a plan in `plans/`: the ordered
steps that carry out the decision, each with how it will be checked. A
plan always derives from an ADR. If there is no decision behind a piece
of work, the agent goes back and gets one first.

A plan is reviewed the same way an ADR is. Unlike an ADR, the agent may
land a plan itself, if you have allowed it to merge pull requests.

## 4. Build: the change

The agent carries out the plan step by step, each on its own branch:

- **Code** is written test-first: the agent writes the docstring, then a
  failing test, then the code that makes it pass.
- **A new skill** is written eval-first: the agent writes the skill's
  description, then a failing evaluation scenario, then the skill itself.

When the last step lands, the agent deletes the plan. An empty `plans/`
folder means no work is in progress, not that nothing has happened.

## What you do, in short

- Take part in the discovery conversation, if there is one.
- Read and merge (or send back) each proposed ADR.
- Answer anything the agent escalates to you.
- Merge other pull requests yourself, unless you have allowed the agent
  to merge them.

The agent keeps the chain moving between stages. Each artefact carries a
short instruction telling the next agent which skill to use, so the work
carries on correctly across a long session or a new one.
