<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $conn = new mysqli("localhost", "root", "", "self_help");

    if ($conn->connect_error) {
        echo json_encode(['status' => 'error', 'message' => 'Database connection failed']);
        exit;
    }

    // Fetch id, member_id, member_name, message, submitted_at
    $sql = "SELECT id, member_id, member_name, message, submitted_at FROM feedbacks ORDER BY id DESC";
    $result = $conn->query($sql);

    $feedbacks = [];

    while ($row = $result->fetch_assoc()) {
        $feedbacks[] = [
            'id'           => $row['id'],
            'member_id'    => $row['member_id'],
            'member_name'  => $row['member_name'],
            'message'      => $row['message'],
            'submitted_at' => $row['submitted_at']
        ];
    }

    echo json_encode(['status' => 'success', 'feedbacks' => $feedbacks]);

    $conn->close();
} else {
    echo json_encode(['status' => 'error', 'message' => 'Invalid request']);
}
?>
