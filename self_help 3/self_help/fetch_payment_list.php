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

    $sql = "SELECT transaction_id, member_id, name, loan_id, amount, paid_amount, final_amount, status, approved_at FROM loan_applications ORDER BY approved_at DESC";
    $result = $conn->query($sql);

    $payments = [];
    if ($result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $payments[] = $row;
        }
        echo json_encode(['status' => 'success', 'payments' => $payments]);
    } else {
        echo json_encode(['status' => 'error', 'message' => 'No records found']);
    }

    $conn->close();
} else {
    echo json_encode(['status' => 'error', 'message' => 'Invalid request']);
}
?>
