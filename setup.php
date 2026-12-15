<?php
$host = explode(':', getenv('YOURLS_DB_HOST'), 2);
$dsn = 'mysql:host='.$host[0].';port='.($host[1] ?? '3306').';dbname='.getenv('YOURLS_DB_NAME');
for ($i = 0; $i < 40; $i++) {
    try {
        $db = new PDO($dsn, getenv('YOURLS_DB_USER'), getenv('YOURLS_DB_PASS'),
            [PDO::ATTR_TIMEOUT => 3]);
        break;
    } catch (PDOException $e) {
        if (in_array($e->errorInfo[1] ?? null, [1044, 1045])) {
            fwrite(STDERR, "MariaDB rejected the credentials.\n");
            exit(1);
        }
        sleep(2);
    }
}
if (!isset($db)) exit(1);
define('YOURLS_ADMIN', true);
define('YOURLS_INSTALLING', true);
$_SERVER['HTTP_HOST'] = parse_url(getenv('YOURLS_SITE'), PHP_URL_HOST);
$_SERVER['REQUEST_URI'] = '/admin/install.php';
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTPS'] = 'on';
require '/var/www/html/includes/load-yourls.php';
if (!yourls_is_installed()) {
    $result = yourls_create_sql_tables();
    if (!empty($result['error'])) {
        fwrite(STDERR, "YOURLS could not complete its installer.\n");
        exit(1);
    }
}
file_put_contents('/tmp/yourls-ready', 'ok');
