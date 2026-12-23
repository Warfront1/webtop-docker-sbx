# Developing webtop-docker-sbx

## Developer Setup

- [Docker Desktop](https://www.docker.com/get-started/) installed
- [Docker Sandbox](https://docs.docker.com/ai/sandboxes/) v0.57.0 or later installed

## Layout

- `base/base.dockerfile` — image contents and Docker toolset.
- `base/base.yaml` — Docker Sandbox v3 workload descriptor.
- `base/start-webtop.sh` — launches XFCE through Selkies without `/init`.
- `mixins/<name>/` — a reusable mixin, using `<name>.yaml` and an optional
  `<name>.dockerfile` when it has image content.
- `variants/<name>/webtop-<name>.yaml` — a user-facing kit set combining the
  base image with one or more mixins.

## Test

```powershell
$env:SBX_KIT_BUILDER = "sandbox"
sbx run --name webtop-dev --publish 127.0.0.1:3001:3001 `
  ./base C:\path\to\workspace
```

Verify the desktop opens and a terminal starts Bash. Then run inside that terminal:

```bash
docker version
docker run --rm hello-world
docker run -d --name webtest --restart unless-stopped -p 8080:80 nginx:alpine
```

Open [http://localhost:8080](http://localhost:8080) in the desktop browser, then check `sbx stop webtop-dev` stops the desktop and port.

To test a variant, run the local base with its mixin and use a separate host port:

```powershell
$env:SBX_KIT_BUILDER = "sandbox"
sbx run --name webtop-opencode-dev --publish 127.0.0.1:3002:3001 `
  ./base C:\path\to\workspace `
  --kit ./mixins/opencode
```

Verify the desktop opens, then run `opencode --version` and `opencode` in its terminal.
