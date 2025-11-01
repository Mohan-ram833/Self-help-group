<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $member_id = $_POST['member_id'] ?? '';
    $member_name = $_POST['member_name'] ?? '';
    $feedback = $_POST['feedback'] ?? '';

    if (empty($member_id) || empty($member_name) || empty($feedback)) {
        echo json_encode(['status' => 'error', 'message' => 'Missing required fields']);
        exit;
    }

    $conn = new mysqli("localhost", "root", "", "self_help");

    if ($conn->connect_error) {
        echo json_encode(['status' => 'error', 'message' => 'Database connection failed']);
        exit;
    }

    $stmt = $conn->prepare("INSERT INTO feedbacks (member_id, member_name, message) VALUES (?, ?, ?)");
    $stmt->bind_param("sss", $member_id, $member_name, $feedback);

    if ($stmt->execute()) {
        echo json_encode(['status' => 'success', 'message' => 'Feedback submitted']);
    } else {
        echo json_encode(['status' => 'error', 'message' => 'Failed to submit feedback']);
    }

    $stmt->close();
    $conn->close();
} else {
    echo json_encode(['status' => 'error', 'message' => 'Invalid request']);
}
?>
