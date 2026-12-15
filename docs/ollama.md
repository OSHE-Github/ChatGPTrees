# Standalone Granite 4.1 setup

For normal use after installation, run **Chat_With_Tree** in Arduino App Lab. The [integrated guide](integrated.md) covers wiring and questions. The terminal chat below is a one-time setup check, not a required startup step.

[Project overview](../README.md) · [Three-question test](ai-check.md) · [Piper playback](voice-setup.md)

The team's setup uses **Ollama** on the Linux side of the **4 GB UNO Q**, with IBM **Granite 4.1 3B**. The board hosts inference; the computer supplies a terminal. The Arduino sketches collect measurements separately. A dedicated inference server is not required for this procedure.

## 1. Connect from your computer

Connect both devices to the same network. Use the board account and address in place of the example values. SSH must already be available. The first download requires internet access.

```bash
ssh username@board-hostname
```

In the board shell, run `timedatectl status`. Confirm clock synchronization before downloading packages. Check available storage with `df -h /` and memory with `free -h`.

## 2. Install and start the model

Follow the [Ollama Linux instructions](https://docs.ollama.com/linux). The team's installation command is below. Review the installer before running it on a shared board. Skip installation if Ollama is already available.

```bash
curl -fsSL https://ollama.com/install.sh | sh
ollama --version
ollama run granite4.1:3b
```

The first launch downloads the [Granite model](https://ollama.com/library/granite4.1:3b). Allow extra time on the 4 GB board. If the client cannot connect, check the local service; if no server is running, start `ollama serve` in another board terminal. If the model cannot fit, record the exact error rather than substituting another host without noting it.

## 3. Check that chat responds

At the interactive prompt, type the team's test question:

> Hello! Can you tell me you're working properly?

A coherent reply checks basic inference only. Enter `/bye` at the chat prompt to return to the shell. Save the output of `ollama list` with the runtime version so another builder can identify the model used.

## 4. Optional offline replay using archived measurements

Copy the extracted project folder onto the board. Change into the directory containing README.md, software and docs. The following **new replay helper** sends the archived feasibility table and one question per invocation. It is not the original demonstration code.

```bash
bash software/ask-tree.sh 1
bash software/ask-tree.sh 2
bash software/ask-tree.sh 3
```

Each call prints its output directory under your home folder. Keep prompt.txt and answer.txt together. Compare the responses to the [answer key](ai-check.md), then manually pass one verified response to [Piper](voice-setup.md). The script does not read live sensors or automatically speak answers.

The contributor supplied setup steps, not a recorded conversation, benchmark or automatic handoff. Keep any new test run separate from the original checkoff record.
