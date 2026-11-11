# Original prompt (source of this skill)

Verbatim prompt from the source guide. The skill adapts it to Flutter; use this as the reference for intent and tone.

---

Act as a senior product designer and frontend engineer. Your task is to study my existing project, consult Apple’s official design guidance, and substantially improve the product’s interface and user experience.

Official references:

* https://developer.apple.com/design/
* https://developer.apple.com/design/human-interface-guidelines/
* https://developer.apple.com/design/resources/

Work through the following steps autonomously:

1. **Understand the project.** Inspect its code, screens, components, styles, assets, and existing design conventions. Determine whether it is a website, a native Apple app, or a cross-platform product. Identify its target users and primary workflows from the available evidence.
2. **Research the relevant guidance.** Consult the current Apple Human Interface Guidelines and design resources. Focus on principles that genuinely apply to this project, including visual hierarchy, typography, spacing, navigation, controls, feedback, accessibility, motion, and responsive behavior. Do not assume that an iOS-specific convention belongs on the web.
3. **Audit the experience.** Find the most consequential usability and visual problems. Prioritize issues that affect clarity, trust, consistency, accessibility, and task completion. Explain each finding with a reference to the relevant screen or component.
4. **Create a coherent design direction.** Define practical rules for type, spacing, color, surfaces, icons, component states, and interaction patterns. Preserve the project’s brand identity. Use Apple’s design principles as a quality benchmark, not as a request to copy Apple’s branding or interface.
5. **Implement the improvements.** Update the actual project code and components. Cover the main user flows, responsive layouts, loading and error states, keyboard use, and accessible contrast where relevant. Reuse existing patterns when they work; improve them when they do not.
6. **Verify the result.** Run the project, inspect the changed screens at appropriate viewport sizes, fix visual or functional regressions, and run the existing build or checks. Do not claim verification you have not performed.

Start with a concise summary of what you found and the changes you intend to make, then carry out the work. Make reasonable design decisions without stopping for approval on routine choices. When finished, report the files changed, the main improvements, what you verified, and any remaining limitations.

Aim for the level of polish, restraint, usability, and attention to detail associated with excellent Apple-platform products—while making the result unmistakably suited to **this** project.
