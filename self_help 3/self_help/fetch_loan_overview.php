<?php
header("Content-Type: application/json");
require_once "config.php";

$member_id = $_POST['member_id'] ?? '';

if (empty($member_id)) {
    echo json_encode(["status" => "error", "message" => "Missing member_id"]);
    exit;
}

$sql = "SELECT amount, loan_id, approved_at, interest_rate 
        FROM loan_applications 
        WHERE member_id = ? AND status = 'accepted' 
        ORDER BY approved_at ASC";

$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $member_id);
$stmt->execute();

$result = $stmt->get_result();

$loans = [];

while ($row = $result->fetch_assoc()) {
    $loans[] = $row;
}

if (count($loans) > 0) {
    echo json_encode([
        "status" => "success",
        "data" => $loans
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "No approved loans found"
    ]);
}

$conn->close();
?>
