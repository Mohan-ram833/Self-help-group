<?php
header("Content-Type: application/json");
require_once "config.php";

$loan_id = $_POST['loan_id'] ?? '';
$amount = $_POST['amount'] ?? '';
$transaction_id = $_POST['transaction_id'] ?? '';

if (empty($loan_id)) {
    echo json_encode(["status" => "error", "message" => "Missing loan_id"]);
    exit;
}
if (empty($amount)) {
    echo json_encode(["status" => "error", "message" => "Missing amount"]);
    exit;
}
if (empty($transaction_id)) {
    echo json_encode(["status" => "error", "message" => "Missing transaction_id"]);
    exit;
}

// ✅ Fetch existing transaction_id (can be empty)
$getSql = "SELECT transaction_id, amount, interest_rate, paid_amount FROM loan_applications WHERE loan_id = ?";
$getStmt = $conn->prepare($getSql);
$getStmt->bind_param("s", $loan_id);
$getStmt->execute();
$getStmt->bind_result($existing_txn, $loan_amount, $interest_rate, $paid_amount);
$getStmt->fetch();
$getStmt->close();

// Add current date to transaction_id in (dd-mm-yyyy) format
$pay_date = date('d-m-Y');
$txn_with_date = $transaction_id . "($pay_date)";
$new_txn = $existing_txn ? $existing_txn . ',' . $txn_with_date : $txn_with_date;

// Calculate final amount (principal + interest)
$final_amount = floatval($loan_amount) + (floatval($loan_amount) * floatval($interest_rate) / 100);
$new_paid_amount = floatval($paid_amount) + floatval($amount);

// Determine status
$status = ($new_paid_amount >= $final_amount) ? 'CLEARED' : 'ACTIVE';

// ✅ Update paid, paid_amount, transaction_id, and status
$sql = "UPDATE loan_applications 
        SET paid = paid + 1, 
            paid_amount = ?, 
            transaction_id = ?,
            status = ?
        WHERE loan_id = ?";

$stmt = $conn->prepare($sql);
$stmt->bind_param("dsss", $new_paid_amount, $new_txn, $status, $loan_id);

if ($stmt->execute()) {
    echo json_encode(["status" => "success", "loan_status" => $status]);
} else {
    echo json_encode(["status" => "error", "message" => "Update failed"]);
}

$conn->close();
?>
