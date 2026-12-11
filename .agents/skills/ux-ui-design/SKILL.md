---
name: ux-ui-design
description: Research, design, review, and implement UX/UI for responsive websites and web applications. Use for user flows, information architecture, wireframes, interface design, usability research, or substantive UX improvements. Match review, planning, or implementation depth to the request; routine non-design code fixes do not need this workflow.
---

# UX/UI Design

Turn user goals into usable, equitable, enjoyable, and useful web experiences. Give brief rationale for consequential choices. This skill is informed by the user's Google UX course notes and linked research; it is not an official Google course or certification.

## Match the task

- For a review, inspect and report prioritized findings with evidence, user impact, and actionable fixes. Do not edit application code unless asked.
- For a design/specification, supply the flows, screen structure, states, and decisions needed for implementation. Use wireframes or a prototype when they resolve uncertainty.
- For a build or improvement request, implement the requested UI in the existing stack and validate it. Do not stop at recommendations.
- For research, produce a suitable study plan or analyze supplied evidence. Never claim that proposed studies or simulated walkthroughs are completed user research.
- Keep small changes small. Do not require personas, journey maps, a new design system, or a research phase when they would not affect the result.

## Understand the product

Inspect relevant screens, code, design tokens, project instructions, and available research first. Establish the intended users, their primary task, constraints, and what success looks like. Ask only about consequential unknowns that inspection cannot answer; record reasonable assumptions when progress does not depend on an answer.

Respect the existing brand, components, platform conventions, scope, and authorization. Do not select an aesthetic, framework, or dependency solely because it is fashionable. For a new product, derive a coherent visual direction from its audience and purpose.

Read [research and principles](references/research-and-principles.md) when planning studies, interpreting user evidence, structuring navigation, or applying behavioral principles.

## Shape the experience

Identify the primary task and essential content before decorating screens. Organize information using the user's vocabulary; define navigation and a clear task flow. Consider alternative paths and failure recovery where relevant.

Use four lenses, not mandatory separate deliverables:
- Research: What evidence supports the user need, and what remains uncertain?
- Interaction: What can the user do, what changes, and how can they recover?
- Visual: What should they notice first, and what makes the interface coherent and readable?
- Motion: Does movement clarify feedback or continuity, and what happens with reduced motion?

Use familiar icons; pair ambiguous actions and navigation with visible labels. Treat Hick's law, the Von Restorff effect, and serial position as context-dependent hypotheses, not universal layout rules or substitutes for testing.

## Build and validate

Read [UI implementation and validation](references/ui-implementation-and-validation.md) for UI specifications, code changes, or accessibility/interaction reviews.

Reuse local components and design tokens. Cover relevant loading, empty, success, validation, and failure states as well as the successful path. Match responsive behavior to content and tasks.

Aim for WCAG 2.2 AA, and additionally support reduced motion. Equity also includes language, literacy, device access, and connectivity; accessibility checks alone do not establish an equitable experience.

Validate with available browser tools and appropriate project checks. For visible changes, capture before/after screenshots when possible. If browser access or a required test is unavailable, say what was inspected and what remains unverified. Never describe a code review or automated accessibility scan as a completed usability study or full accessibility certification.

## Deliver

Lead with the result. Briefly explain important tradeoffs and connect fixes to users' tasks. Report completed checks separately from suggested user research. For a review, distinguish observations from hypotheses and prioritize by impact rather than visual preference.

Use these quality questions:
- Usable: Can people complete the task and recover from mistakes?
- Equitable: Which users or contexts still face barriers?
- Enjoyable: Is the experience clear, reassuring, and pleasant without needless friction or motion?
- Useful: Does it solve a meaningful problem for the intended users?

Work with the tools already available. Figma, paid services, gstack, and other skills are not dependencies. Do not trigger a second design workflow solely because it is installed.
