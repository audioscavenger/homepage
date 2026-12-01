<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/banner_light@2x.png">
    <img src="images/banner_dark@2x.png" width="65%">
  </picture>
</p>

> **This repository is Homepage Reborn**, a deployment fork of
> [gethomepage/homepage](https://github.com/gethomepage/homepage). The application is
> upstream's; what differs is how it is installed and updated.
>
> It runs in an **Alpine 3.24 LXC with 1 CPU, 256 MiB RAM and 1 GiB disk**: the
> installer deploys a prebuilt release bundle, so the container needs no toolchain.
>
> Everything below this banner describes the application, and applies unchanged.

<p align="center">
  A modern, <em>fast</em>, secure <em>fully proxied</em>, highly customizable application dashboard with integrations for over 100 services and translations into multiple languages. Easily configured via YAML files or through docker label discovery.
</p>

<p align="center">
  <img src="images/1.png?v=2" />
</p>

<p align="center">
  <a href="https://github.com/audioscavenger/homepage-reborn/actions/workflows/docker-publish.yml"><img alt="GitHub Workflow Status (with event)" src="https://img.shields.io/github/actions/workflow/status/audioscavenger/homepage-reborn/docker-publish.yml"></a>
  &nbsp;
  <a href="https://crowdin.com/project/gethomepage" target="_blank"><img src="https://badges.crowdin.net/gethomepage/localized.svg"></a>
  &nbsp;
  <a href="https://discord.gg/k4ruYNrudu"><img alt="Discord" src="https://img.shields.io/discord/1019316731635834932"></a>
  &nbsp;
  <a href="https://gethomepage.dev/" title="Docs"><img title="Docs" src="https://img.shields.io/badge/docs-gethomepage.dev-00617f"/></a>
  &nbsp;
  <a href="https://www.paypal.com/ncp/payment/VG7BBL2254M6G" title="Donate">
    <img alt="Sponsor via PayPal" src="https://img.shields.io/github/sponsors/audioscavenger">
  </a>
</p>

# Features

With features like quick search, bookmarks, weather support, a wide range of integrations and widgets, an elegant and modern design, and a focus on performance, Homepage is your ideal start to the day and a handy companion throughout it.

- **Fast** - Cached dashboard data and optimized assets keep page loads quick.
- **Secure** - All API requests to backend services are proxied, keeping your API keys hidden. Constantly reviewed for security by the community.
- **For Everyone** - Images built for AMD64, ARM64.
- **Full i18n** - Support for over 40 languages.
- **Service & Web Bookmarks** - Add custom links to the homepage.
- **Docker Integration** - Container status and stats. Automatic service discovery via labels.
- **Service Integration** - Over 100 service integrations, including popular starr and self-hosted apps.
- **9Router Widget** - Provider, model, combo and active-request counts from a [9Router](https://github.com/decolua/9router) instance. See the [widget docs](docs/widgets/services/9router.md).
- **Information & Utility Widgets** - Weather, time, date, search, and more.
- **And much more...**

## Proxmox LXC Integration

Homepage Reborn ships as a Proxmox LXC installer that deploys a prebuilt release bundle to an Alpine 3.24 container with 1 CPU, 256 MiB RAM and 1 GiB disk. There is no build toolchain and no package manager work on the container side; updates install a published release the same way. See [On Proxmox LXC](#on-proxmox-lxc) for the install command and how to change those defaults.

## Docker Integration

Homepage has built-in support for Docker, and can automatically discover and add services to the homepage based on labels. See the [Docker Service Discovery](https://gethomepage.dev/configs/docker/#automatic-service-discovery) page for more information.

## Service Widgets

Homepage also has support for hundreds of 3rd-party services, including all popular \*arr apps, and most popular self-hosted apps. Some examples include: Radarr, Sonarr, Lidarr, Bazarr, Ombi, Tautulli, Plex, Jellyfin, Emby, Transmission, qBittorrent, Deluge, Jackett, NZBGet, SABnzbd, etc. As well as service integrations, Homepage also has a number of information providers, sourcing information from a variety of external 3rd-party APIs. See the [Service](https://gethomepage.dev/widgets/) page for more information.

## Information Widgets

Homepage has built-in support for a number of information providers, including weather, time, date, search, glances and more. System and status information presented at the top of the page. See the [Information Providers](https://gethomepage.dev/widgets/) page for more information.

## Customization

Homepage is highly customizable, with support for custom themes, custom CSS & JS, custom layouts, formatting, localization and more. See the [Settings](https://gethomepage.dev/configs/settings/) page for more information.

# Getting Started

For configuration options, examples and more, [please check out the homepage documentation](http://gethomepage.dev).

## Security Notice 🔒

Please note that when using features such as widgets, Homepage can access personal information (for example from your home automation system). To keep your information private, if Homepage is reachable from any untrusted network, it:

1. **must** sit behind a reverse proxy (and/or VPN) that enforces authentication, TLS, and strictly validates Host headers.
2. An optional built-in OIDC login flow or simple password login is available (opt-in) offering a simple “authenticated or not” guard.

## On Proxmox LXC

The installer creates the container and deploys the latest release:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/audioscavenger/homepage-reborn/main/scripts/homepage.sh)"
```

That gives an Alpine 3.24 container with `var_cpu=1`, `var_ram=256` (MiB), `var_disk=1` (GiB) and `var_version=3.24`.

Every default can be overridden on the command line, which is how you pin the container ID, its network and its size:

```bash
mode=mydefaults var_ctid=115 var_net="192.168.2.37/22" var_mac="50:90:00:00:02:37" var_hostname=homepage var_disk=4 var_ram=1024 var_cpu=4 bash -c "$(curl -fsSL https://raw.githubusercontent.com/audioscavenger/homepage-reborn/main/scripts/homepage.sh)"
```

Run `update` inside the container to install the next release. It keeps `config/` and `.env`, and rolls back to the previous bundle if the new one fails to start.

## With Docker

Using docker compose:

```yaml
services:
  homepage:
    image: ghcr.io/audioscavenger/homepage-reborn:latest
    container_name: homepage
    environment:
      HOMEPAGE_ALLOWED_HOSTS: homepage.example.com # required, may need port. See gethomepage.dev/installation/#homepage_allowed_hosts
      PUID: 1000 # optional, your user id
      PGID: 1000 # optional, your group id
    ports:
      - 3000:3000
    volumes:
      - /path/to/config:/app/config # Make sure your local config directory exists
      - /var/run/docker.sock:/var/run/docker.sock:ro # optional, for docker integrations
    restart: unless-stopped
```

or docker run:

```bash
docker run --name homepage \
  -e HOMEPAGE_ALLOWED_HOSTS=homepage.example.com \
  -e PUID=1000 \
  -e PGID=1000 \
  -p 3000:3000 \
  -v /path/to/config:/app/config \
  -v /var/run/docker.sock:/var/run/docker.sock:ro \
  --restart unless-stopped \
  ghcr.io/audioscavenger/homepage-reborn:latest
```

## From Source

First, clone the repository:

```bash
git clone https://github.com/audioscavenger/homepage-reborn.git
```

Then install dependencies and build the production bundle:

```bash
pnpm install
pnpm build
```

If this is your first time starting, copy the `src/skeleton` directory to `config/` to populate initial example config files.

Finally, run the server in production mode:

```bash
HOMEPAGE_ALLOWED_HOSTS=homepage.example.com:1234 pnpm start
```

# Configuration

Please refer to the [homepage documentation website](https://gethomepage.dev/) for more information. Everything you need to know about configuring Homepage is there. Please read everything carefully before asking for help, as most questions are answered there or are simple YAML configuration issues.

# Development

Install NPM packages, this project uses [pnpm](https://pnpm.io/) (and so should you!):

```bash
pnpm install
```

Start the development server:

```bash
pnpm dev
```

Open [http://localhost:3000](http://localhost:3000) to start.

This is a [Next.js](https://nextjs.org/) application, see their documentation for more information.

# Documentation

The homepage documentation is available at [https://gethomepage.dev/](https://gethomepage.dev/).

Homepage uses Zensical for documentation. To run the documentation locally, first install the dependencies:

```bash
uv sync
```

Then run the development server:

```bash
uv run zensical serve # or build, to build the static site
```

# Support & Suggestions

If you have any questions, suggestions, or general issues, please start a discussion on the [Discussions](https://github.com/audioscavenger/homepage-reborn/discussions) page.

## Troubleshooting

In addition to the docs, the [troubleshooting guide](https://gethomepage.dev/troubleshooting/) can help reveal many basic config or network issues. If you're having a problem, it's a good place to start.

## Contributing & Contributors

Contributions are welcome! Please see the [CONTRIBUTING.md](CONTRIBUTING.md) file for more information.

Thanks to the over 200 contributors who have helped make this project what it is today!
