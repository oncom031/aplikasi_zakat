<?php
$source = 'C:\\Users\\Yusuf\\.gemini\\antigravity-ide\\brain\\9324b1f9-c9a2-42da-a408-5ae88fecfa1a\\green_header_pattern_1783472216770.png';
$destDir = 'd:\\aplikasi_zakat\\frontend_flutter\\assets\\images';
$dest = $destDir . '\\green_header_pattern.png';

if (!is_dir($destDir)) {
    mkdir($destDir, 0777, true);
}

if (copy($source, $dest)) {
    echo "Image copied successfully to $dest\n";
} else {
    echo "Failed to copy image\n";
}
