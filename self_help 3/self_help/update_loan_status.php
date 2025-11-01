<?php
header("Content-Type: application/json");
require_once "config.php";

// 🔹 Get inputs
$id = $_POST['id'] ?? '';
$status = $_POST['status'] ?? '';
$interest_rate = $_POST['interest_rate'] ?? null;

if (empty($id) || empty($status)) {
    echo json_encode(["status" => "error", "message" => "Missing required fields"]);
    exit;
}

$loan_id = null;
$final_amount = null;

if ($status === 'accepted') {
    // 🔹 Fetch amount and tenure from DB
    $query = "SELECT amount, tenure FROM loan_applications WHERE id = ?";
    $stmtFetch = $conn->prepare($query);
    $stmtFetch->bind_param("i", $id);
    $stmtFetch->execute();
    $stmtFetch->bind_result($amount, $tenure);
    $stmtFetch->fetch();
    $stmtFetch->close();

    if ($amount === null || $interest_rate === null) {
        echo json_encode(["status" => "error", "message" => "Loan amount or interest rate not found"]);
        exit;
    }

    // 🔹 Calculate final_amount (Simple Interest)
    $amount = floatval($amount);
    $rate = floatval($interest_rate);
    $final_amount = $amount + ($amount * $rate / 100);  // Total = Principal + Interest

    // 🔹 Generate loan_id
    $loan_id = 'LN' . date('Ymd') . rand(1000, 9999);

    // 🔹 Update record with final_amount and loan_id
    $sql = "UPDATE loan_applications 
            SET status = ?, interest_rate = ?, final_amount = ?, loan_id = ?, approved_at = NOW()
            WHERE id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("ssdsi", $status, $interest_rate, $final_amount, $loan_id, $id);
} else {
    // 🔹 For denied
    $sql = "UPDATE loan_applications 
            SET status = ?, interest_rate = ?, approved_at = NOW()
            WHERE id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("ssi", $status, $interest_rate, $id);
}

// 🔹 Execute and Respond
if ($stmt->execute()) {
    echo json_encode([
        "status" => "success",
        "loan_id" => $loan_id,
        "final_amount" => $final_amount
    ]);
} else {
    echo json_encode(["status" => "error", "message" => "Update failed"]);
}

$conn->close();
?>
