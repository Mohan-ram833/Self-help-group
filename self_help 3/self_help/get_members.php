<?php
header("Content-Type: application/json");
include 'config.php';
$memberID = $_GET['member_id'] ?? '';

if (!$memberID) {
    echo json_encode(["success" => false, "message" => "Missing member_id"]);
    exit;
}

$sql = "SELECT * FROM members WHERE member_id = ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $memberID);
$stmt->execute();
$result = $stmt->get_result();

if ($row = $result->fetch_assoc()) {
    echo json_encode(["success" => true, "member" => $row]);
} else {
    echo json_encode(["success" => false, "message" => "Member not found"]);
}

$conn->close();
?>
