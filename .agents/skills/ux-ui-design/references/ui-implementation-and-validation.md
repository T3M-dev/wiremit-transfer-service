# UI implementation and validation

Use only the checks relevant to the requested flow. For existing projects, follow repository instructions and the established stack.

## Specify and implement the experience

- Establish the primary task, screen hierarchy, and primary action. Use realistic content rather than placeholder copy that hides layout problems.
- Reuse design tokens for type, spacing, color, surfaces, borders, and component states. Propose new tokens only for a concrete need.
- Make density, grouping, alignment, and typography serve scanning and comprehension. Do not apply the same aesthetic to every product.
- Let layouts respond to their content: test narrow, intermediate, and wide widths, long labels, long values, and zoom. Keep essential actions usable on touch and keyboard.
- Prefer native semantic controls. Give fields visible labels, useful instructions, and actionable errors; preserve recoverable input. Do not use placeholders as the only labels.
- Define pending, empty, success, invalid, unavailable, and failure states when the operation can enter them. Prevent accidental repeat submissions and give a clear way to retry when appropriate.
- Preserve existing permissions, validation, security controls, and business rules while changing presentation.
- For handoff-only work, describe component behavior and state transitions sufficiently for an implementer; do not pretend a static mockup demonstrates working interactions.

## Accessible and inclusive defaults

Use [WCAG 2.2](https://www.w3.org/TR/WCAG22/) Level AA as the target, not a claim of certification. Check applicable criteria and exceptions against the source.

- Text contrast: at least 4.5:1 for ordinary text and 3:1 for qualifying large text. Essential control boundaries and graphical information generally need 3:1 against adjacent colors where the criterion applies.
- Support keyboard operation, sensible focus order, visible focus, and focus that is not entirely hidden by sticky content. Dialogs need appropriate focus entry, containment when modal, dismissal, and return.
- Supply meaningful names, roles, and states. Announce important dynamic status changes appropriately without repeatedly interrupting assistive technology users.
- Avoid using color, position, shape, or motion as the only way to convey necessary information.
- WCAG 2.2 AA target size is generally 24 by 24 CSS pixels or sufficient spacing, with exceptions; prefer larger comfortable targets where practical.
- Check text resizing to 200% and reflow at a width equivalent to 320 CSS pixels. Content such as a data table may require two-dimensional layout; contain its scrolling without forcing the whole page sideways.
- Consider readable language, translation expansion, unfamiliar terminology, limited bandwidth, and older devices based on the audience. Do not infer that all users have the same resources or expertise.

Automated checks cover only part of accessibility. Report which keyboard, visual, and assistive-technology checks were actually performed.

## Motion

Use motion to clarify change, orientation, or feedback. Avoid decorative movement that competes with the task or delays input. Honor prefers-reduced-motion for nonessential animation while keeping status and state changes understandable.

Disabling interaction-triggered motion is covered by [WCAG 2.3.3, Level AAA](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html); reduced-motion support is an additional default here, not an AA requirement mislabelled as such. Other applicable rules for flashing and automatically moving content still need consideration.

## Validation and evidence

For a UI change, exercise the primary task and relevant recovery paths in the browser when tools are available. Check:
- Representative narrow and wide layouts, long content, and zoom/reflow.
- Keyboard navigation, focus, labels, and applicable contrast.
- Pending, empty, invalid, and failed operations relevant to the change.
- Reduced-motion behavior if animation is present.
- Existing project lint, syntax, or regression checks appropriate to the changed code.

Capture before/after screenshots at matching viewports for visible changes when possible. Keep screenshots and fixtures free of unnecessary personal data. Screenshots establish appearance, not keyboard behavior or usability.

If a browser, backend, test account, or assistive technology is unavailable, report the limitation explicitly. Static inspection is useful but does not establish end-to-end success. Do not add tooling or test frameworks solely to satisfy this checklist.

For proposed user testing, define realistic tasks and observable outcomes such as unaided completion, errors, time on task where relevant, and comprehension. Record proposed tests separately from completed checks. Connect remaining uncertainty to the next useful test rather than inventing evidence or numerical UX scores.
