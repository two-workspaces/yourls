<?php
header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store');
?>
<!doctype html><title>YOURLS setup</title>
<main style="font:18px system-ui;margin:10% auto;max-width:36em">
<h1>YOURLS setup</h1>
<p><?= htmlspecialchars(getenv('SETUP_MESSAGE')) ?></p>
<p>Check Variables and deploy logs on Railway, then redeploy.</p>
</main>
