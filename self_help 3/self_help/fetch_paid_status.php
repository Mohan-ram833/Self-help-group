<?php
header("Content-Type: application/json");
require_once "config.php";

$loan_id = $_POST['loan_id'] ?? '';
if (empty($loan_id)) {
    echo json_encode(["status" => "error", "message" => "Missing loan_id"]);
    exit;
}

$sql = "SELECT paid, transaction_id FROM loan_applications WHERE loan_id = ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $loan_id);
$stmt->execute();
$stmt->bind_result($paid, $transaction_id);
if ($stmt->fetch()) {
    echo json_encode([
        "status" => "success",
        "paid" => intval($paid),
        "transaction_id" => $transaction_id ?? ""
    ]);
} else {
    echo json_encode(["status" => "error", "message" => "Loan not found"]);
}
$stmt->close();
$conn->close();
?>
