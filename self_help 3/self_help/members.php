<?php
header('Content-Type: application/json');

include 'config.php';

$result = $conn->query("SELECT * FROM members");

$members = [];
$base_url = "http://localhost/self_help/";

while($row = $result->fetch_assoc()) {
    $pan_full_path = $row["pan_image_path"] ? $base_url . $row["pan_image_path"] : "";
    $aadhar_full_path = $row["aadhar_image_path"] ? $base_url . $row["aadhar_image_path"] : "";

    // Optionally check if file exists on disk
    if ($row["pan_image_path"] && !file_exists($row["pan_image_path"])) {
        $pan_full_path = "";
    }
    if ($row["aadhar_image_path"] && !file_exists($row["aadhar_image_path"])) {
        $aadhar_full_path = "";
    }

    $members[] = [
        "id" => (int)$row["id"],
        "member_id" => $row["member_id"],
        "name" => $row["name"],
        "password" => $row["password"],
        "gender" => $row["gender"],
        "dob" => $row["dob"],
        "aadhar_no" => $row["aadhar_no"],
        "pan_no" => $row["pan_no"],
        "address" => $row["address"],
        "email" => $row["email"],
        "phone_no" => $row["phone_no"],
        "pan_image_path" => $pan_full_path,
        "aadhar_image_path" => $aadhar_full_path,
        "created_at" => $row["created_at"],
        "role" => $row["role"]
    ];
}

echo json_encode(["success" => true, "members" => $members]);
?>
