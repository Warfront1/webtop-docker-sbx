# webtop-docker-sbx

A disposable Linux desktop accessible through your browser, isolated by [Docker Sandbox](https://docs.docker.com/ai/sandboxes/) and ready to run containers without exposing your host’s Docker socket.

## Prerequisites

- [Docker Sandbox](https://docs.docker.com/ai/sandboxes/) v0.57.0 or later installed

## Setup

```bash
# Tip: Before running the command, `cd` into the directory you want to mount as the workspace.
sbx run --name webtop --publish 127.0.0.1:3001:3001 docker.io/warfront1pub/webtop-docker-sbx:latest
```

Open [https://localhost:3001](https://localhost:3001); the self-signed certificate warning is expected.

## Variants

| Variant | Image | Description |
| --- | --- | --- |
| OpenCode | `docker.io/warfront1pub/webtop-opencode:latest` | Adds the OpenCode CLI. |

<details>
<summary>OpenCode</summary>

```bash
sbx run --name webtop-opencode --publish 127.0.0.1:3002:3001 docker.io/warfront1pub/webtop-opencode:latest
```

Open [https://localhost:3002](https://localhost:3002), then run `opencode` in a terminal and use `/connect` to configure a provider.
The variant adds no OpenCode-specific network access; provider and model-catalog endpoints require approval.

</details>

## Security

Keep desktop publishing on `127.0.0.1`. The desktop has no authentication and must not be exposed to a LAN or the internet. Docker access is root-equivalent only inside the sandbox; the host Docker socket is not mounted.

## Development

See [DEVELOPERS.md](DEVELOPERS.md).
