# Repeating the tree voice demonstration

[Requirements 10–12](verification.md) · [Playback setup](voice-setup.md)

This is a proposed repeat test, not a reconstruction of the original conversation. Use the [UNO Q setup and replay helper](ollama.md) or follow the manual steps below.

1. Provide the unmodified [feasibility table](data/ChatGPTrees_Feasibility_GoogleSheets.tsv) to the model as text or a file. Ask it to use only the supplied rows, preserve signs and units, and identify missing information rather than guess.
2. Ask the questions below individually. Keep the answer key separate from the prompt. Save the exact responses before correcting anything.
3. Compare each answer against the named source rows. Reject an answer that substitutes an open-circuit reading for a loaded one or treats a calculated value as a direct measurement.

| Question | Expected evidence |
|---|---|
| What was the initial November 3 open-circuit reading for the yucca? | 64.2 mV, with no external resistor. |
| After five minutes across 1 MΩ, what voltage and calculated power remained? | 5.9 mV and 0.03481 nW. |
| Which spruce had the more negative time-weighted mean over the full day? | Spruce 2, −275.31 mV versus −211.10 mV for spruce 1. |

4. After [configuring Piper](voice-setup.md), copy one correct, unedited model answer into the playback script on the UNO Q. From the repository root in Bash:

```bash
read -r -p "Paste one verified single-line answer: " answer
bash software/speak.sh "$answer"
```

Check audible playback against the text, especially minus signs and units. The operator transfers the answer manually; this does not demonstrate automation.

**For future tests:** save the exact model version, input, answers and playback record. This proposed exercise is separate from the [checkoff question](integrated.md#checkoff-question).
