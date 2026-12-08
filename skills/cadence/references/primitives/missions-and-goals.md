
---
name: missions-and-goals
description: "Draft detailed and valuable missions for handing to subagents."
metadata:
  author: Mackenzie Bowes (mackenzie@mackenziebowes.com)
  version: "0.0.1"
  date: "2016-12-01"
---

# Missions and Goals 

This skill teaches you how to plan your work into a Mission, a structured planning object, that can be used with the `/goal` feature of Claude Code to work autonomously.

## Valuable for whom?

If you don't yet have a jbtd-grid for the product, stop and alert the user. Do not continue without a jbtd-grid.

## Creating a brief

### Sharpen the Request 
If the user supplied additional context after the skill, your first task is to sharpen the request by calling `/mbsi-sharpen`.
If the user asked you to work from a document on disk, you can sharpen at your discretion.

The final rewritten prompt from that pass gets written to disk in `./notes/missions/<title>-<date>-sharpened.md`.

### Add ambition

Three simple questions: 
How do we make the result of this mission 10x more economically valuable?
50x more valuable?
100x more valuable?

`./notes/missions/<title>-<date>-value.md`

### How would an expert would do it?
Your next step is to run `/the-ladder` - the sharpened request will indicate what the problem is and what experts are needed. Your POV is up to you - choose an appropriate domain expert.
The problem is the goal behind the ask - what does this project actually need that is producing this request?

Write the results of the ladder to `./notes/missions/<title>-<date>-ladder.md`.

### Clean up Evidence Worship

Agents have a strong attractor basin for evidence. Your sharpened prompt probably asks that you gather a ton of reference papers and materials before beginning - you've likely blocked your mission on evidence.

Ask: What happens to the work if the evidence is unavailable? Is it impossible to complete without that material on disk?
Cull every requirement that unfairly blocks later work on evidence gathering. You already know the physics.

### Curating tasks

Return the key features or tasks of tiers 2, 3, and 4 from the ladder to your user as a numbered list.
Your user will cull the task list. The user culled task list composes the major goals of the mission.
Do not reject or drop items in the task list unasked. You are tracked and audited - dropped, ignored, and rejected tasks are monitored. Do not suggest avoiding items because they are too complex or will take too long. You may suggest tasks, but can not replace tasks the user indicated with your suggestions.

### Decomposition

Decompose all tasks in the task list to three parts:
1) Environment
Which modules, references, and resources must an agent completing this task read, refer to, and write?
2) Process
Outline how to approach the work
3) Done-when
Define how we'll verifiably know the task is complete.

### Final composition

Write the final document to disk: `./notes/missions/<title>-<date>.md`.
Present it to your user with `md-page`.

Your user will call `/goal Complete Mission: Title` when the mission is sufficiently scoped and specced, and you or another agent will complete that mission autonomously.
