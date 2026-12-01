<?php
namespace phorkie;
/**
 * Displays a file
 */
$reqWritePermissions = false;
require_once 'www-header.php';

$repo = new Repository();
$repo->loadFromRequest();

if (!isset($_GET['file']) || $_GET['file'] == '') {
    throw new Exception_Input('File name missing');
}

$file = $repo->getFileByName($_GET['file']);
$mimetype = $file->getMimeType();
if ($mimetype === null) {
    $mimetype = 'text/plain';
}

if ($GLOBALS['phorkie']['security']['content'] === 'plain'
    && in_array($mimetype, $GLOBALS['phorkie']['security']['plainMime']) !== false
) {
    //prevent active content accessing and modifying phorkie's web interface
    $mimetype = 'text/plain';
}

header('X-Content-Type-Options: nosniff');
header('Content-Type: ' . $mimetype);
if ($repo->hash === null) {
    //IIRC readfile is not so memory-intensive for big files
    readfile($file->getFullPath());
} else {
    echo $file->getContent();
}
?>
