<?php
// Enable error display for debugging
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

header('Content-Type: application/json');
include 'config.php';

// ✅ Validate required POST fields
$required = ['member_id', 'name', 'gender', 'dob', 'aadhar_no', 'pan_no', 'address', 'email', 'phone_no'];

foreach ($required as $field) {
    if (empty($_POST[$field])) {
        echo json_encode([
            "status" => "error",
            "message" => "Missing field: $field"
        ]);
        exit;
    }
}

// ✅ Get POST data
$member_id  = $_POST['member_id'];
// Enforce member_id format: M followed by 4 digits
if (!preg_match('/^M\d{4}$/', $member_id)) {
    echo json_encode([
        "status" => "error",
        "message" => "Member ID must be in format M1001"
    ]);
    exit;
}
$name       = $_POST['name'];
$gender     = $_POST['gender'];
$dob        = $_POST['dob'];
$aadhar_no  = $_POST['aadhar_no'];
$pan_no     = $_POST['pan_no'];
$address    = $_POST['address'];
$email      = $_POST['email'];
$phone_no   = $_POST['phone_no'];

// ✅ Prepare upload folder
$upload_dir = 'uploads/';
if (!file_exists($upload_dir)) {
    mkdir($upload_dir, 0777, true);
}

// ✅ File validation rules
$allowed_types = ['image/jpeg', 'image/png'];
$max_file_size = 5 * 1024 * 1024; // 5 MB

// ✅ Upload PAN Image
$pan_image_path = "";
if (!empty($_FILES["pan_image"]["name"])) {
    $pan_type = $_FILES["pan_image"]["type"];
    $pan_size = $_FILES["pan_image"]["size"];
    $pan_tmp  = $_FILES["pan_image"]["tmp_name"];

    if (!in_array($pan_type, $allowed_types)) {
        echo json_encode([
            "status" => "error",
            "message" => "PAN image must be JPG or PNG"
        ]);
        exit;
    }

    if ($pan_size > $max_file_size) {
        echo json_encode([
            "status" => "error",
            "message" => "PAN image is too large (max 5MB)"
        ]);
        exit;
    }

    $pan_image_path = $upload_dir . uniqid("pan_") . "_" . basename($_FILES["pan_image"]["name"]);
    if (!move_uploaded_file($pan_tmp, $pan_image_path)) {
        echo json_encode([
            "status" => "error",
            "message" => "Failed to upload PAN image"
        ]);
        exit;
    }
}

// ✅ Upload Aadhar Image
$aadhar_image_path = "";
if (!empty($_FILES["aadhar_image"]["name"])) {
    $aadhar_type = $_FILES["aadhar_image"]["type"];
    $aadhar_size = $_FILES["aadhar_image"]["size"];
    $aadhar_tmp  = $_FILES["aadhar_image"]["tmp_name"];

    if (!in_array($aadhar_type, $allowed_types)) {
        echo json_encode([
            "status" => "error",
            "message" => "Aadhar image must be JPG or PNG"
        ]);
        exit;
    }

    if ($aadhar_size > $max_file_size) {
        echo json_encode([
            "status" => "error",
            "message" => "Aadhar image is too large (max 5MB)"
        ]);
        exit;
    }

    $aadhar_image_path = $upload_dir . uniqid("aadhar_") . "_" . basename($_FILES["aadhar_image"]["name"]);
    if (!move_uploaded_file($aadhar_tmp, $aadhar_image_path)) {
        echo json_encode([
            "status" => "error",
            "message" => "Failed to upload Aadhar image"
        ]);
        exit;
    }
}

// ✅ Generate password in format p1001, p1002, ...
function generatePassword() {
    return 'p' . random_int(1000, 9999);
}
$password = generatePassword();

// ✅ Insert into DB
$stmt = $conn->prepare("INSERT INTO members 
(member_id, name, gender, dob, aadhar_no, pan_no, address, email, phone_no, pan_image_path, aadhar_image_path, password)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");

if (!$stmt) {
    echo json_encode([
        "status" => "error",
        "message" => "SQL Prepare failed: " . $conn->error
    ]);
    exit;
}

$stmt->bind_param("ssssssssssss", $member_id, $name, $gender, $dob, $aadhar_no, $pan_no, $address, $email, $phone_no, $pan_image_path, $aadhar_image_path, $password);

if ($stmt->execute()) {
    echo json_encode([
        "status" => "success",
        "message" => "Member registered successfully",
        "member_id" => $member_id,
        "password" => $password
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Insert failed: " . $stmt->error
    ]);
}

$stmt->close();
$conn->close();
?>
}

$stmt->close();
$conn->close();
?>
