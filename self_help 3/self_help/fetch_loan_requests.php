<?php
// fetch_loan_requests.php

header("Content-Type: application/json");
include 'config.php';

$sql = "SELECT id, member_id, name, amount, purpose, tenure, submitted_at, status, interest_rate FROM loan_applications ORDER BY submitted_at DESC";
$result = $conn->query($sql);

$loanRequests = [];

if ($result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        $loanRequests[] = $row;
    }
    echo json_encode([
        "status" => "success",
        "data" => $loanRequests
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "No loan applications found."
    ]);
}

$conn->close();
?>
