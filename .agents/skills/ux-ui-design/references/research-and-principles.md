# Research and principles

Read the relevant sections for the task. These are practical summaries and design applications, not a reproduction of Google's course. Source links were reviewed on 2026-10-08; verify changing standards and unfamiliar claims when needed.

## Research that changes a decision

Start with a research question and the decision it will inform. Interviews help explore needs and context; observing realistic tasks reveals usability problems; card sorting explores groupings; tree testing evaluates findability without visual styling. Select the method for the question.

A useful study plan identifies intended participants (including users at risk of exclusion), recruitment criteria, realistic tasks, neutral prompts, observations to capture, and success indicators. Scale the study to uncertainty and consequences; do not prescribe a universal participant count.

Ask about concrete recent experiences instead of inviting praise or predictions. For example, ask "Tell me about the last time you submitted this form" rather than "Would this simpler form help you?" Avoid teaching the interface during an evaluation.

Look for confirmation bias, leading wording, unrepresentative recruitment, social desirability, and the effects of observation. Seek contradictory evidence. Separate what people say, what they do, and your interpretation. Do not generalize a small qualitative sample into population statistics.

Use supplied research responsibly: omit unnecessary identifying details from artifacts. Hypothetical personas and walkthroughs must be labeled as assumptions, never evidence. When participants are unavailable, provide the study plan and a heuristic review with explicit limits.

Sources:
- [Google UX curriculum](https://grow.google/certificates/ux-design/): user-centered design, wireframes, prototypes, research, testing, and iteration.
- [Avoid leading questions](https://www.nngroup.com/articles/leading-questions/).
- [Confirmation bias in UX](https://www.nngroup.com/articles/confirmation-bias-ux/).

## Information architecture

Structure content and functionality around users' tasks and vocabulary. Navigation is the visible means of moving through that structure, not the whole architecture. For a substantial change, identify core content groups, meaningful labels, relationships, and how users know where they are. Validate uncertain groupings or findability rather than treating an internal organization chart as a sitemap.

Produce a compact sitemap or task flow only when it helps resolve or communicate the change. Preserve established routes and terminology unless there is a reason to change them.

Source: [Information architecture versus navigation](https://www.nngroup.com/articles/ia-vs-navigation/).

## Psychology: application and limits

These effects describe tendencies under particular conditions. Their application to a live interface is a hypothesis to validate; they do not establish a guaranteed conversion improvement.

| Principle | Design application | Limit or misuse |
| --- | --- | --- |
| Hick's law | Reduce unnecessary decision complexity; use meaningful grouping, clear defaults, or progressive disclosure. | Do not impose a fixed maximum number of choices or hide essential functionality. Familiarity, task type, and organization matter. |
| Von Restorff effect (isolation effect) | Use selective distinction to make important information memorable, such as a primary action among secondary actions. | If everything is emphasized, distinction disappears. Do not rely on color alone or use prominence to deceive. |
| Serial position effect | Consider that first and last items in a sequence can be easier to recall. | Recall is not the same as discoverability or task completion. Preserve logical, chronological, and conventional ordering when appropriate. |

Sources and further reading:
- [Hick's law](https://lawsofux.com/hicks-law/).
- [Von Restorff effect](https://lawsofux.com/von-restorff-effect/).
- [Serial position effect](https://lawsofux.com/serial-position-effect/).

## Icons and comprehension

Icons can support recognition and scanning, but their meaning depends on experience and context. Pair unfamiliar or ambiguous actions with visible text, especially navigation. Tooltips and accessible names serve different needs and do not replace visible labels for sighted users who cannot infer meaning.

Reuse a consistent icon set already present in the product. Check comprehension in context; recognizing the depicted object does not prove users understand the action.

Source: [Icon usability](https://www.nngroup.com/articles/icon-usability/).

## Two feedback loops

Interaction feedback connects an action to its visible result: acknowledge input, show pending work, communicate outcomes, and offer recovery. Avoid fake progress, premature success messages, and errors that discard recoverable user input.

The design learning loop connects observations to improvements: identify a problem, propose a change, evaluate it, and iterate. Define relevant signals such as task completion, errors, findability, or reported confidence. Treat analytics as evidence to investigate, not proof of causality.

Source: [Visibility of system status](https://www.nngroup.com/articles/visibility-system-status/).
