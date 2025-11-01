<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

// Include your database connection
include 'config.php';

// Check if the request method is POST (optional but recommended)
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    // Query to fetch loan details
    $query = "SELECT loan_id, name, amount, tenure, paid_amount, final_amount, status, 
                     IFNULL(approved_at, '') AS approved_at 
              FROM loan_applications 
              ORDER BY submitted_at DESC";

    $result = $conn->query($query);

    $loans = [];

    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $loans[] = [
                'loan_id'      => $row['loan_id'],
                'name'         => $row['name'],
                'amount'       => $row['amount'],
                'tenure'       => $row['tenure'],
                'paid_amount'  => $row['paid_amount'],
                'final_amount' => $row['final_amount'],
                'status'       => $row['status'],
                'approved_at'  => $row['approved_at']
            ];
        }
    }

    echo json_encode($loans);

    // Close the connection
    $conn->close();

} else {
    // If not POST request, return empty array
    echo json_encode([]);
}
?>
