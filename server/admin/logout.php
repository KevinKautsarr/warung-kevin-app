<?php
require 'sesi.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $_SESSION = [];
    session_destroy();
}
header('Location: login.php');
