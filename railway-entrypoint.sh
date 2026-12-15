#!/bin/bash
set -u
port=${PORT:-8080}
notice() {
  echo "YOURLS setup: $1" >&2
  export SETUP_MESSAGE="$1"
  exec php -S "0.0.0.0:$port" -t /tmp /opt/notice.php
}
[[ ${YOURLS_SITE:-} =~ ^https://[a-zA-Z0-9.-]+$ ]] || notice 'Set YOURLS_SITE to the HTTPS address without a trailing slash.'
[[ ${YOURLS_USER:-} =~ ^[a-zA-Z][a-zA-Z0-9_-]*$ ]] || notice 'Set YOURLS_USER to a username starting with a letter.'
pass=${YOURLS_PASS:-}
key=${YOURLS_COOKIEKEY:-}
(( ${#pass} >= 12 && ${#key} >= 32 )) || notice 'YOURLS_PASS needs 12 or more characters and YOURLS_COOKIEKEY needs 32 or more.'
for var in YOURLS_DB_HOST YOURLS_DB_USER YOURLS_DB_PASS YOURLS_DB_NAME; do
  [[ -n ${!var:-} ]] || notice "Restore $var on the YOURLS service."
done
# Keep the admin, API and stats private even if an optional variable was changed.
export YOURLS_PRIVATE=true YOURLS_DEBUG=false
unset YOURLS_PASS_FILE YOURLS_USER_FILE YOURLS_SITE_FILE
# PHP Apache images can regain a deleted MPM symlink on Railway.
rm -f /etc/apache2/mods-enabled/mpm_{event,worker}.{conf,load}
sed -i "s/^Listen 8080$/Listen $port/" /etc/apache2/ports.conf
sed -i "s/:8080/:$port/g" /etc/apache2/sites-enabled/000-default.conf
# Omit query parameters (legacy API clients can include credentials).
sed -i 's/%r/%m %U %H/g' /etc/apache2/apache2.conf
# Upstream prepares the document root for any command starting with apache2.
# Never expose a partially installed site. Require an explicit success marker
# because a PHP bootstrap failure can exit with status zero.
if ! container-entrypoint.sh apache2 -v; then
  notice 'Could not prepare the application files. Check the plugins volume.'
fi
printf '%s\n' '<?php header("Location: /admin/", true, 302);' > index.php
rm -f /tmp/yourls-ready
php /opt/setup.php
[[ -f /tmp/yourls-ready ]] || notice 'Database setup failed. Check the MariaDB service and YOURLS_DB variables.'
printf 'ready\n' > health.txt
apache2-foreground &
child=$!
trap 'kill -TERM "$child" 2>/dev/null; wait "$child"; exit 0' TERM INT
wait "$child"
notice 'The web server stopped. Check the deployment logs.'
