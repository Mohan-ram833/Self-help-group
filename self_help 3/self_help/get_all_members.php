<?php
include 'config.php';

$response = [];

$query = "SELECT member_id, name FROM members ORDER BY id ASC";
$result = mysqli_query($conn, $query);

$members = [];
while ($row = mysqli_fetch_assoc($result)) {
    $members[] = $row;
}

$response['status'] = "success";
$response['members'] = $members;

echo json_encode($response);
?>
