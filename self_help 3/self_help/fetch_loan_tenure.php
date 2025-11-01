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

    $stmt = $conn->prepare("SELECT amount, tenure, approved_at, interest_rate, loan_id, status FROM loan_applications WHERE member_id = ? ORDER BY approved_at DESC LIMIT 1");
    $stmt->bind_param("s", $member_id);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows > 0) {
        $loan = $result->fetch_assoc();

        // If status is CLEARED, do not return loan details
        if (isset($loan['status']) && strtoupper($loan['status']) === 'CLEARED') {
            echo json_encode(['status' => 'cleared', 'message' => 'Loan is cleared']);
        } else {
            // Ensure correct data types (all strings for Swift Codable matching)
            $loanData = [
                'amount' => strval($loan['amount']),
                'tenure' => strval($loan['tenure']),
                'approved_at' => strval($loan['approved_at']),
                'interest_rate' => strval($loan['interest_rate']),
                'loan_id' => strval($loan['loan_id']),
                'status' => isset($loan['status']) ? strval($loan['status']) : null
            ];

            echo json_encode([
                'status' => 'success',
                'data' => $loanData
            ]);
        }
    } else {
        echo json_encode(['status' => 'error', 'message' => 'No loan found']);
    }

    $stmt->close();
    $conn->close();
} else {
    echo json_encode(['status' => 'error', 'message' => 'Invalid request']);
}
?>
