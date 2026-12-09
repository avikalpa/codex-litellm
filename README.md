# codex-litellm

Use the Codex CLI agent loop against any model behind a LiteLLM gateway, while sharing
`~/.codex/sessions` cleanly with stock `codex`. One history, two CLIs, each keeping its own
defaults.

> **Maintenance mode.** The patchset sits on upstream Codex `rust-v0.132.0`
> and stays usable, but it is no longer where new agent work happens. It can be revived when the
> economics favour it again.

```sh
curl -fsSL https://raw.githubusercontent.com/yggdrasilhq/yggterm/main/scripts/install.sh | sh
ynpx @avikalpa/codex-litellm
codex-litellm exec "Summarize this repository"
```

## Why a patchset and not a fork

Official Codex is still the better choice for the OpenAI-hosted harness, the cleanest flagship
OpenAI path and the least bridge complexity. codex-litellm is for a different job: one Codex CLI
talking to many providers through LiteLLM, agentic repository editing with non-OpenAI models, and
cost control and model experiments without abandoning the Codex workflow. It stays a patchset close
to upstream rather than growing into a separate product line, and its default LiteLLM runtime path
is `/responses`.

The quick start installs yggterm, which brings `ynpm` and `ynpx`, then downloads and launches the
latest verified package generation, installing the `codex-litellm` command.

## First-Time Setup

`codex-litellm` is meant to use the same default home as Codex: `~/.codex`.

On first interactive launch it runs a small LiteLLM setup flow that asks for:
- `LITELLM_BASE_URL`
- `LITELLM_API_KEY`
- an optional default model slug

The setup writes the LiteLLM profile to `~/.codex/config.toml` and stores secrets in `~/.codex/.env`. You can also preconfigure those values yourself:

```bash
mkdir -p ~/.codex
cat > ~/.codex/.env <<'EOF2'
LITELLM_BASE_URL=http://localhost:4000/v1
LITELLM_API_KEY=your-litellm-api-key
EOF2
```

Then define the LiteLLM provider and profile in `~/.codex/config.toml`:

```toml
[model_providers.litellm]
name = "LiteLLM"
base_url = "http://localhost:4000/v1"
env_key = "LITELLM_API_KEY"
wire_api = "responses"

[profiles.codex-litellm]
model = "vercel/maa/minimax-m2.7-highspeed"
model_provider = "litellm"
```

For most users, either the first-run setup or this manual config is enough to get started.

## First Run

Start the interactive CLI:

```bash
codex-litellm
```

Or run a one-shot command:

```bash
codex-litellm exec "Summarize this repository"
codex-litellm exec "Refactor this function" --model vercel/maa/minimax-m2.7-highspeed
```

If you already use plain `codex`, you can keep doing that. The two CLIs are meant to coexist.

## Shared Sessions

`codex` and `codex-litellm` intentionally share the same session store under `~/.codex/sessions`.

That gives you one history, but two runtime defaults:
- `codex` keeps the plain Codex provider and model defaults
- `codex-litellm` keeps the LiteLLM provider and the `codex-litellm` profile defaults

When you resume an old session from the other CLI, the active executable stays in charge of how the next turn is routed.

Practical consequence:
- resuming a plain Codex session from `codex-litellm` keeps LiteLLM active
- resuming a LiteLLM session from `codex` keeps plain Codex active
- the two CLIs should not clobber each other's remembered default model

This is intentional: one shared history, with separate runtime defaults for each CLI.

## Where to go next

- [docs/GUIDE.md](docs/GUIDE.md): model selection, economics, the semantic cache, the `/responses`
  path, how models are judged, troubleshooting and building from source.
- [docs/SUPPORTED_MODELS.md](docs/SUPPORTED_MODELS.md), [docs/MODEL_BEHAVIOR.md](docs/MODEL_BEHAVIOR.md)
- Every other page is indexed in [docs/README.md](docs/README.md).

## License

Software is Apache-2.0; documentation is CC BY 4.0 (`LICENSE-docs-CC-BY-4.0.txt`). See `NOTICE`.
