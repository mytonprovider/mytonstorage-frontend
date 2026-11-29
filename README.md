# 💎 My TON Storage

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![TypeScript](https://img.shields.io/badge/TypeScript-blue?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![React](https://img.shields.io/badge/React-blue?logo=react&logoColor=white)](https://react.dev/)
[![Docker](https://img.shields.io/badge/Docker-blue?logo=docker&logoColor=white)](https://www.docker.com/)

![My TON Storage](public/banner.png)

**My TON Storage** is a web app for storing files in TON Storage. Upload files or a whole folder, pick the
providers that will keep them, choose how long storage is paid for, and deploy the storage contract from your
wallet — then watch every contract's proof status on the second tab. Theme and language are remembered by the
browser.

## Usage

Requires Node 22 and pnpm 11.

1. Install dependencies:

   ```bash
   pnpm install
   ```

2. Start the dev server:

   ```bash
   pnpm dev
   ```

The app starts on `:5173`. The services it talks to sit on other origins, so the dev server proxies them:
`/api` reaches the mytonstorage backend, `/mtpo` the provider catalog and `/toncenter` the toncenter API.
Point the client at those paths in `.env.local`, otherwise it calls the absolute URLs and the browser blocks
them:

```
VITE_API_URL=
VITE_MTPO_URL=/mtpo
VITE_TONCENTER_URL=/toncenter
```

TON Connect ties the wallet proof to the origin named in the wallet manifest, and the backend validates that
origin against its own `SYSTEM_HOST`. To sign in against the production backend, advertise its manifest:

```
VITE_TONCONNECT_MANIFEST_URL=https://mytonstorage.org/tonconnect-manifest.json
```

To work against a backend of your own, serve the app, `/api` and `/tonconnect-manifest.json` from one HTTPS
origin, and name that host in the backend's `SYSTEM_HOST`. `BACKEND_PROXY_TARGET`, `CATALOG_PROXY_TARGET` and
`TONCENTER_PROXY_TARGET` override where the dev proxy forwards.

### Production build

```bash
pnpm build
```

The app is built into static files in `dist/`, served by any static host. To check the result locally:

```bash
pnpm preview
```

Unit tests cover `src/lib`:

```bash
pnpm test
```

Five build-time variables are baked into the bundle. For the three service URLs an empty value means the app
calls its own origin; `VITE_SITE_URL` has to name the origin the app is served from, because the wallet
manifest is written at build time and cannot fall back to it:

| Variable                       | Description                                              | Default                     |
|--------------------------------|----------------------------------------------------------|-----------------------------|
| `VITE_API_URL`                 | Base URL of the mytonstorage backend                     | `https://mytonstorage.org`  |
| `VITE_MTPO_URL`                | Base URL serving the provider catalog and checks         | `https://mytonprovider.org` |
| `VITE_TONCENTER_URL`           | Base URL of the toncenter API                            | `https://toncenter.com`     |
| `VITE_SITE_URL`                | Origin the app is served from, for manifest and previews | `https://mytonstorage.org`  |
| `VITE_TONCONNECT_MANIFEST_URL` | Manifest to advertise when not served from this origin   | built from `VITE_SITE_URL`  |

To build for another origin:

```bash
VITE_API_URL=https://example.com \
VITE_SITE_URL=https://example.com \
pnpm build
```

## Docker

To run a self-hosted instance (behind your own reverse proxy, for example) without installing Node:

```bash
docker compose up -d --build
```

The app is served on `${PORT}`, which falls back to `:8080`. One image serves any origin: the container reads
three variables when it starts and writes them into `index.html` and the wallet manifest. Copy `.env.example`
to `.env` and set `PORT` and these variables there — compose reads `.env` on its own.

| Variable                  | Description                                              | Default                    |
|---------------------------|----------------------------------------------------------|----------------------------|
| `SITE_URL`                | Origin the app is served from, for manifest and previews | `https://mytonstorage.org` |
| `API_URL`                 | Base URL of the mytonstorage backend                     | `https://mytonstorage.org` |
| `TONCONNECT_MANIFEST_URL` | Manifest to advertise when not served from this origin   | built from `SITE_URL`      |

An empty variable counts as unset. A value that is not an http(s) URL, or ends with a slash, stops the
container at start. The catalog and toncenter keep their built-in defaults.

By default the container is plain static hosting: it answers with the app and nothing else, so `/api` has
to be served on the same origin by the proxy in front of it.

An instance that has no backend of its own can borrow the production one. `staging.conf` proxies `/api`
to `https://mytonstorage.org`, and a second compose file mounts it into nginx:

```bash
docker compose -f compose.yaml -f compose.staging.yaml up -d --build
```

Point `TONCONNECT_MANIFEST_URL` at the production manifest in that setup: the backend only accepts
a ton-proof signed for its own domain.

To only build the static files without Node or a running container:

```bash
docker build --target dist --output dist .
```

Pass `VITE_API_URL`, `VITE_SITE_URL` and `VITE_TONCONNECT_MANIFEST_URL` with `--build-arg`, or these files keep
the placeholders the container fills at start.

### Published image

CI publishes every commit on `dev` and `master` as
`ghcr.io/mytonprovider/mytonstorage-frontend:<first 7 characters of the commit>`. To run one for your own origin:

```bash
docker run -d -p 8080:80 \
  -e SITE_URL=https://example.com \
  -e API_URL=https://example.com \
  ghcr.io/mytonprovider/mytonstorage-frontend:<tag>
```

## Deployment

Every pull request to `dev` or `master` runs lint, tests, build and an image build in CI. A push to `dev`
publishes the image and deploys it to the dev site, a push to `master` to the main one.

Static hosting on a separate domain — GitHub Pages included — does not work for this app. The backend
sets its session cookie `SameSite=Strict`, serves no CORS headers, and ton-proof only accepts a signature
whose domain matches the backend host, so the app has to answer on the same origin as `/api` and the
wallet manifest.

## License

This repository is distributed under the [Apache License 2.0](LICENSE).
