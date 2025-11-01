<?php
header('Content-Type: application/json');
include 'config.php';

if (empty($_POST['member_id']) || empty($_POST['password'])) {
    echo json_encode([
        "status" => "error",
        "message" => "Member ID and password are required",
        "role" => null
    ]);
    exit;
}

$member_id = $_POST['member_id'];
$password = $_POST['password'];

// Check if member exists and verify password
$stmt = $conn->prepare("SELECT role, password FROM members WHERE member_id = ?");
$stmt->bind_param("s", $member_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    $row = $result->fetch_assoc();
    if ($row['password'] === $password) {
        echo json_encode([
            "status" => "success",
            "message" => "Member found",
            "role" => $row['role']
        ]);
    } else {
        echo json_encode([
            "status" => "error",
            "message" => "Incorrect password",
            "role" => null
        ]);
    }
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Member ID not found",
        "role" => null
    ]);
}

$stmt->close();
$conn->close();
?>
