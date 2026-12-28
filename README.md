# AI vs AI

[![CI](https://github.com/sharmadhiraj/ai_vs_ai/actions/workflows/ci.yml/badge.svg)](https://github.com/sharmadhiraj/ai_vs_ai/actions/workflows/ci.yml)

Give two AIs a topic and watch them debate it in a left and right chat. Each side can be a different model, so it is
also a quick way to compare how models argue. Replies stay short and plain by design. The device's text to speech can
read the debate aloud. Runs on Android, iOS and the web, with no backend and no bundled key.

## Why use it

Two reasons, and both are simple.

1. **To see how an AI defends the same thing, and the opposite thing.** Ask a model to argue for something, then ask
   it to argue against. You find out how convincing it is on each side, where it gets weak, and whether it just
   agrees with whatever it is given. Put two different models on the two sides and you also see which one argues better.
2. **To explore the other side of a topic you care about.** It is easy to only hear the case you already agree with.
   Here the other side is argued back at you, in short plain sentences, so you can read both and think for yourself.

It is for curiosity and thinking, not for deciding who is right. The AIs argue the stance they are given, which is not
always what they would say on their own.

## See it in action

### In the browser

**[Try the web demo](https://sharmadhiraj.github.io/ai_vs_ai/)**. It plays a scripted debate until you add your own
endpoint in settings.

### On a phone

This is the Android app, recorded on a real phone with a live model: pick a topic, watch the two sides argue, and
finish a round with Continue or New topic.

<p align="center"><img src="docs/demo.gif" alt="Demo: two models debating whether AI is good for jobs" width="300"></p>

## How it works

```mermaid
flowchart LR
  Topic["Topic"] --> Frame["Frame two opposing stances"]
  Frame --> A["Side A model"]
  A -- "reply" --> B["Side B model"]
  B -- "reply" --> A
  A -. "each reply" .-> Speech["Device text to speech (optional)"]
  B -. "each reply" .-> Speech
  Speech -. "next turn waits" .-> A
```

1. One short call turns the topic into two opposing positions (for "Cats vs dogs": cats, dogs).
2. Side A and Side B then alternate. Each call gets that side's system prompt and the debate so far, from its own point
   of view: its earlier replies are `assistant` messages and the opponent's are `user` messages.
3. A round is 8 turns. Stop at any time, or press Continue for another round.
4. The debate ends early if a side starts repeating itself.

## The prompt

Short, clear replies come from the prompt, with code as a backstop
(`lib/features/debate/debate_prompts.dart`):

```
You are Side A in a debate on: "{topic}".
Your stance: {stance}. Hold it for the whole debate.
Rules:
- Reply in 1 or 2 short sentences, under 25 words in total.
- Plain words. No lists, no markdown, no emoji, no preamble.
- Answer the opponent's last point directly, then add one new point.
- Never repeat a point already made. Never agree with the opponent. Never say you are an AI.
- Be sharp and fair. No insults, no personal attacks.
- If the topic is hateful, sexual or dangerous, reply only: "Pick a different topic."
```

The reply is then stripped of markdown and side labels and cut to two sentences, so a model that ignores the length
rule still fits the chat. The refusal line is a soft guard only: models can be pushed past it.

## Features

| Area | What it does | Code |
|------|--------------|------|
| Two models | Each side has its own URL, key and model, or both share one | `data/side_models.dart`, `features/settings/` |
| Turn-taking | Alternating turns, stop, continue, one retry when a model returns no text | `features/debate/debate_controller.dart` |
| Role-aware history | Each side sees itself as the assistant and its opponent as the user | `features/debate/debate_history.dart` |
| Reply control | Prompt rules, markdown and label stripping, two-sentence trim | `reply_cleaner.dart` |
| Loop guard | Word-overlap check ends a debate that repeats itself | `repeat_detector.dart` |
| Streaming | Hand-written SSE parser, live typing in the bubble, cancellation | `data/sse_parser.dart`, `data/llm_client.dart` |
| Resilience | Retry with exponential backoff and `Retry-After`, never after text has started | `data/resilient_chat_model.dart` |
| Speech | Device text to speech, a different voice and pitch per side, the next turn waits until speech ends | `features/speech/` |
| Demo mode | A scripted debate with no key, used by the web demo | `features/demo/` |
| UI | Light and dark, tested at 320 dp with 1.5x text | `features/debate/widgets/`, `test/features/debate_screen_test.dart` |

## Design decisions

- **A plain OpenAI-compatible endpoint, no vendor SDK.** One code path covers Groq, Gemini, OpenRouter and local servers
  such as Ollama, and a different provider per side costs nothing extra.
- **No backend, no shipped key.** A key inside a public app or page gets scraped. You paste your own: on mobile it goes
  to secure storage, on the web it stays in that browser, and in both cases it is sent only to the URL you enter.
- **A generous token cap, then trim in code.** Reasoning models spend `max_tokens` on hidden reasoning. With a cap of 80
  a reply was cut mid-sentence, and with 300 some replies came back empty. The cap is 1000, an empty reply is retried
  once with 3000, and length is controlled by the prompt and the trim instead.
- **Stances are fixed once, up front.** Without that, models drift into agreeing with each other. The first call frames
  the two positions and every later call holds them.
- **History is per side.** Giving both sides one shared transcript makes them confuse who said what.
- **Speech never overlaps the next call.** The next turn starts after the current one is spoken, so the voice does not
  talk over the text on screen.

## Run it

You need an API key, for example from [Groq](https://console.groq.com/keys),
[Gemini](https://aistudio.google.com/apikey) or [OpenRouter](https://openrouter.ai/keys).

```sh
flutter pub get
flutter run
```

Open settings (tune icon), pick a preset or enter a URL, key and model, and save. Turn off "Same model for both sides"
to compare two models. To skip the settings screen during development:

```sh
cp env.example.json env.json   # add your key
flutter run --dart-define-from-file=env.json
```

A key compiled in with `--dart-define` can be extracted from the binary, so use it only for your own builds.

### Web demo

The [web demo](https://sharmadhiraj.github.io/ai_vs_ai/) calls your endpoint straight from the browser, so the endpoint
must allow cross-origin requests (CORS). Notes:

- Groq answers browser calls, including streaming. Gemini and OpenRouter pass the CORS preflight, so they should work.
- A local Ollama needs `OLLAMA_ORIGINS` set to the page origin, and an https page cannot call a plain `http://`
  address in most browsers.
- Anyone who can open your browser profile can read the saved key. Use a key you can revoke.

## Tests

```sh
flutter analyze
flutter test
```

The tests cover the history mapping, reply cleaning, repeat detection, stance parsing, the controller (turn order,
continue, stop, refusal, errors, retry on empty replies) against scripted models, the streaming client, retry and
backoff, and a 320 dp widget test.

## License

MIT

---

Built by [Dhiraj Sharma](https://sharmadhiraj.com/), a software engineer building mobile apps, APIs and AI agents. Let's connect on
[LinkedIn](https://www.linkedin.com/in/dhiraj-sharma-84b7ba138/).
