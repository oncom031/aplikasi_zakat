<?php
$target = __DIR__ . '/storage/app/public';
$link = __DIR__ . '/public/storage';

if (file_exists($link)) {
    echo "Link already exists\n";
    exit;
}

// Try using junction on Windows via exec
if (strtoupper(substr(PHP_OS, 0, 3)) === 'WIN') {
    $command = "mklink /j " . escapeshellarg($link) . " " . escapeshellarg($target);
    echo "Running: $command\n";
    exec($command, $output, $returnVar);
    print_r($output);
    if ($returnVar === 0) {
        echo "Junction created successfully!\n";
        exit;
    }
}

// Fallback to PHP symlink
if (symlink($target, $link)) {
    echo "Symlink created successfully!\n";
} else {
    echo "Failed to create symlink.\n";
}
