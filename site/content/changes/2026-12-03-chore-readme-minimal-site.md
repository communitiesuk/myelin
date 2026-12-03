---
title: A shorter README, and a requirements page on the site
date: 2026-12-03
theme: Project site
refs: ["docs/adr/0007-readme-requirements-and-opinions.md", "plans/0025-readme-minimal-site-source-of-truth.md", "#233", "#234", "#235", "#236", "#237"]
---
The README now keeps only what a new user needs before starting: what
myelin is, how to install it, its requirements and opinions, and a link to
this site, which is now the main guide to using it. A new requirements page
lists what a repository needs, what myelin recommends, the permission that
lets the agent land its own work, and the model floor. The requirements and
the install-scope warning are generated from one source into the README and
the site, and a test fails if either copy falls out of step. The README's
roadmap moved to Coming next, with a new issue for each direction that did
not have one.
