<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $member_id = $_POST['member_id'] ?? '';
    $name = $_POST['name'] ?? '';
    $gender = $_POST['gender'] ?? '';
    $dob = $_POST['dob'] ?? '';
    $aadhar_no = $_POST['aadhar_no'] ?? '';
    $phone_no = $_POST['phone_no'] ?? '';
    $email = $_POST['email'] ?? '';
    $address = $_POST['address'] ?? '';

    if (empty($member_id)) {
        echo json_encode(['status' => 'error', 'message' => 'Missing member_id']);
        exit;
    }

    $conn = new mysqli("localhost", "root", "", "self_help");
    if ($conn->connect_error) {
        echo json_encode(['status' => 'error', 'message' => 'Database connection failed']);
        exit;
    }

    $stmt = $conn->prepare("UPDATE members SET name=?, gender=?, dob=?, aadhar_no=?, phone_no=?, email=?, address=? WHERE member_id=?");
    $stmt->bind_param("ssssssss", $name, $gender, $dob, $aadhar_no, $phone_no, $email, $address, $member_id);

    if ($stmt->execute()) {
        echo json_encode(['status' => 'success']);
    } else {
        echo json_encode(['status' => 'error', 'message' => 'Update failed']);
    }

    $stmt->close();
    $conn->close();
} else {
    echo json_encode(['status' => 'error', 'message' => 'Invalid request']);
}
?>
