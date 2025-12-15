<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

include 'koneksi.php';

$result = $conn->query("SELECT * FROM todos ORDER BY id DESC");

$data = [];

while ($row = $result->fetch_assoc()) {
    $data[] = [
        "id" => $row["id"],
        "todoText" => $row["todoText"],
        "isDone" => $row["isDone"]
    ];
}

echo json_encode($data);
