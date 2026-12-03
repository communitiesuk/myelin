---
title: Proposed - the site becomes the main home of myelin's documentation
date: 2026-12-03
theme: Project site
refs: ["docs/adr/0007-readme-requirements-and-opinions.md", "#223"]
---
With guides and docs now on the project site, the README and the site were
starting to say the same things in two places. This proposed change to an
existing decision makes the site the source of truth for using myelin. The
README shrinks to what someone needs before installing: what myelin is, how
to install it, a link to the site, its requirements and opinions, a warning
about installing in more than one place, and notes for people working on
myelin itself. The requirements and the install warning would be generated
into both the README and the site from one source, so the two cannot drift.
