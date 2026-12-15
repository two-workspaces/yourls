# Deploy and Host YOURLS on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/url-shortener?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=url-shortener)

[YOURLS](https://github.com/YOURLS/YOURLS) is a self-hosted URL shortener written in PHP. Choose custom keywords, see click counts and referrers, and create short links from your own apps. This template runs YOURLS 1.10.6 with Apache and a private MariaDB database.

## About Hosting YOURLS

Open the Railway domain to reach `/admin/`. Sign in with `YOURLS_USER` (initially `admin`) and the generated `YOURLS_PASS` on the Variables tab. The installer runs before Apache starts. There's no public sign-up or setup step.

The variables define the login on every deployment. To rotate credentials, change the password and `YOURLS_COOKIEKEY` together, then redeploy. This invalidates existing cookies and API signatures. Use a generated password of at least 12 characters.

Connect your own short domain in Networking. Set `YOURLS_SITE` to its HTTPS address without a trailing slash. Keep the old domain connected while its links are in use. Short links use permanent redirects, which browsers may cache.

The admin area, statistics and API require authentication. Anyone with a short link can follow it. Click logs can include IP addresses, referrers and browser details. To disable detailed logging, add `YOURLS_NOSTATS=true`. The upstream installer adds three example links. You can remove them from the dashboard.

## Common Use Cases

- Give printed materials a short, memorable address.
- Measure which campaign sends readers to your site.
- Automate branded links with the YOURLS API. Use POST so credentials stay out of URLs.

## Dependencies for YOURLS Hosting

The private MariaDB 11.4 service keeps links, settings and click data on its volume at `/var/lib/mysql`. The YOURLS service keeps plugins at `/var/www/html/user/plugins`. Back up both before upgrades. Only install plugins you trust.

### Deployment Dependencies

- [YOURLS documentation](https://yourls.org/docs)
- [YOURLS API](https://yourls.org/docs/guide/advanced/api)
- [Template source](https://github.com/two-workspaces/yourls)

### Implementation Details

The wrapper uses the official `yourls:1.10.6-apache` image and the built-in installation functions. Apache denies access to the installer and configuration files. The template enforces private mode and limits Apache to 12 workers. MariaDB has a 64 MiB InnoDB buffer pool. Railway checks `/health.txt`. A setup notice explains invalid variables or database setup failures. Correct the settings and redeploy.

**Memory and cost.** With 0.5 GB or 1 GB per service, repeated redirects, login pages and stats checks used roughly 55 MiB for YOURLS and 110 MiB for MariaDB. Allow about $2 per month for memory at that level, plus CPU, storage and network traffic. A busy link or a large click history can raise usage.

**Visitor addresses.** Apache reads the visitor address from Railway's edge so statistics can distinguish visitors. The Apache access log omits query strings. Follow your privacy policy when collecting click data.

## Why Deploy YOURLS on Railway?

Railway manages the HTTPS endpoint, private database network and persistent volumes. Use a single replica per volume.

An independent community template with no affiliation with YOURLS. YOURLS and this wrapper are MIT licensed.
