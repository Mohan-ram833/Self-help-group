<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $member_id = $_POST['member_id'] ?? '';

    if (empty($member_id)) {
        echo json_encode(['status' => 'error', 'message' => 'Missing member_id']);
        exit;
    }

    $conn = new mysqli("localhost", "root", "", "self_help");

    if ($conn->connect_error) {
        echo json_encode(['status' => 'error', 'message' => 'Database connection failed']);
        exit;
    }

    $sql = "SELECT member_id, name, gender, dob, aadhar_no, phone_no, email, address FROM members WHERE member_id = '$member_id' LIMIT 1";
    $result = $conn->query($sql);

    if ($result->num_rows > 0) {
        $row = $result->fetch_assoc();
        echo json_encode(['status' => 'success', 'profile' => $row]);
    } else {
        echo json_encode(['status' => 'error', 'message' => 'Profile not found']);
    }

    $conn->close();
} else {
    echo json_encode(['status' => 'error', 'message' => 'Invalid request']);
}
?>