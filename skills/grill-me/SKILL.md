---
name: grill-me
description: Use when you want to clarify a request, test whether a plan holds up, or practice an interview. This skill asks focused questions and summarizes what’s settled or gives feedback on your interview answers.
disable-model-invocation: true
---

# Grill Me

Ask questions until the user's request, idea, or decision is clear enough for their next step. A mock interview has a different finish: practice the requested scenario and give useful feedback. Match the conversation to the purpose; a technical design is one branch, not the default.

## Run the conversation

1. **Start from what is known.** Use the conversation and any material the user references. Identify what they want to clarify or practice, and what the result is for. If the aim is already clear, start with the first consequential question instead of asking them to restate it.
2. **Check facts before asking.** For clarification or design, consult accessible sources when a fact matters. Ask the user about their intent, constraints, or judgment—not facts you can look up. If a missing fact would change the outcome and you cannot verify it, name the uncertainty. Use a subagent only when authorized.
3. **Ask the next consequential questions.** Ask for a concrete example when a term or outcome is vague; use a contrasting example when it distinguishes two interpretations. Put dependent questions in later rounds. Batch only independent questions that are easier to answer together. For a decision, give a recommendation and the trade-off when you have enough evidence. For an open discovery question, offer a tentative interpretation without assuming it is what the user wants.
4. **Update and stop.** Use each answer to settle or reframe decisions; don't repeat settled questions, and accept explicit delegation. Stop as soon as two people reading the resulting brief would agree on the requested outcome, consequential constraints, and next step. Summarize what was agreed and distinguish assumptions, deferred decisions, and genuine blockers. Ask for confirmation only where a consequential interpretation remains unsettled. A clarified request is a valid result on its own; don't turn it into a design, spec, or implementation unless requested or already authorized.

## Choose the line of questioning

- **Fill in a request.** Ask for the missing behavior, boundary, or acceptance example that would change the result. If the main case is clear but an edge case is not, ask about that case instead of starting the interview over. Stop at the requested level of detail.
- **Stress-test an idea, plan, or decision.** Find the assumption that would most change the recommendation if wrong. Ask about a real example, counterexample, or trade-off that could settle it. Report what holds up and what remains uncertain; don't manufacture alternatives when the evidence already settles the choice.
- **Mock interview.** Use the given role, topic, or rubric; ask for only the setup needed to begin. Ask one question at a time and follow up on the user's answer. In simulation mode, don't give away the recommended answer before they respond; save hints for coaching mode or when requested. Stop at the agreed scope or when the user ends the simulation. Give feedback tied to specific answers and one concrete way to improve.

### When technical design is part of the ask

Use these lenses where they could change the decision, not as mandatory interview stages. Don't jump to a schema or process diagram before understanding what the user needs.

- **Need and options.** State the background, desired outcome, and any important non-goal. Check how the system works now. Compare reuse, extension, and a new design only where there is a real choice; recommend the simplest fit and name its cost.
- **Terms and ownership.** Use a concrete scenario to find the object or objects the workflow is about. Agree on names, what makes two instances the same, and who owns each lifecycle. Distinguish core objects from inputs, jobs, and outputs. Use [domain-modeling](../domain-modeling/SKILL.md) for deeper glossary work if needed.
- **Storage.** Where persistence matters, agree on the source of truth, who writes it, and which values are derived or temporary. Call out consistency or migration only if the design depends on it. No new storage is a valid answer.
- **Flow.** Trace the same example from trigger to observable outcome. If relevant, walk one retry, edit, deletion, or partial failure. If a step contradicts the agreed terms or source of truth, revisit that decision rather than adding another step to patch the story.

For example, in a media workflow, **Asset** (素材) might be the object users return to, while an export job owns only its execution state. Ask whether re-importing the same bytes creates a new Asset only if identity affects the requested behavior. For a retry feature, check whether retrying should rerun the job without recreating the Asset or losing edits. If the ask is just to clarify what “retry” should do, settle that behavior and stop; a complete schema redesign is not the deliverable.

Decision rounds are inspired by [Matt Pocock's grilling](https://github.com/mattpocock/skills/blob/72188b29f453b07d5759c56e303e1542cb1cea92/skills/productivity/grilling/SKILL.md).
