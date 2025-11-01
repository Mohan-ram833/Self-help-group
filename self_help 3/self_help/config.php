<?php
$host = "localhost";     // Hostname (default for XAMPP)
$db   = "self_help";     // Your database name
$user = "root";          // Default username for XAMPP
$pass = "";              // No password in default XAMPP

// Create DB connection
$conn = new mysqli($host, $user, $pass, $db);

// Check connection
if ($conn->connect_error) {
    die(json_encode([
        "status" => "error",
        "message" => "Connection failed: " . $conn->connect_error
    ]));
}
?>
