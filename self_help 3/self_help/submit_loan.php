<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST");

// Check if the content type is multipart/form-data
if (strpos($_SERVER["CONTENT_TYPE"], "multipart/form-data") === false) {
    echo "Error: Content-Type must be multipart/form-data";
    exit;
}

include 'config.php';

// Read data from $_POST
$member_id = $_POST['member_id'] ?? '';
$name      = $_POST['name'] ?? '';
$amount    = $_POST['amount'] ?? '';
$purpose   = $_POST['purpose'] ?? '';
$tenure    = $_POST['tenure'] ?? '';

if (empty($member_id) || empty($name) || empty($amount) || empty($purpose) || empty($tenure)) {
    echo "Error: All fields are required.";
    exit;
}

$sql = "INSERT INTO loan_applications (member_id, name, amount, purpose, tenure)
        VALUES (?, ?, ?, ?, ?)";

$stmt = $conn->prepare($sql);
if (!$stmt) {
    echo "SQL Prepare failed: " . $conn->error;
    exit;
}

$stmt->bind_param("sssss", $member_id, $name, $amount, $purpose, $tenure);

if ($stmt->execute()) {
    echo "Success";
} else {
    echo "SQL Execute failed: " . $stmt->error;
}

$stmt->close();
$conn->close();
?>
