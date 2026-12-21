# Developing webtop-docker-sbx

## Developer Setup

- [Docker Desktop](https://www.docker.com/get-started/) installed
- [Docker Sandbox](https://docs.docker.com/ai/sandboxes/) v0.57.0 or later installed

## Layout

- `webtop-docker-sbx/webtop-docker-sbx.dockerfile` — image contents and Docker toolset.
- `webtop-docker-sbx/webtop-docker-sbx.yaml` — Docker Sandbox v3 workload descriptor.
- `webtop-docker-sbx/start-webtop.sh` — launches XFCE through Selkies without `/init`.

## Test

```powershell
$env:SBX_KIT_BUILDER = "sandbox"
sbx run --name webtop-dev --publish 127.0.0.1:3001:3001 `
  ./webtop-docker-sbx C:\path\to\workspace
```

Verify the desktop opens and a terminal starts Bash. Then run inside that terminal:

```bash
docker version
docker run --rm hello-world
docker run -d --name webtest --restart unless-stopped -p 8080:80 nginx:alpine
```

Open [http://localhost:8080](http://localhost:8080) in the desktop browser, then check `sbx stop webtop-dev` stops the desktop and port.
